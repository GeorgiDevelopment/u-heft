import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/domain/reminders/notification_planner.dart';
import 'package:uheft/domain/reminders/notification_texts.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';

/// Inhalt einer Benachrichtigung zum Antippen: welches Kind, welche Seite.
class NotificationPayload {
  const new(this.childId, this.route);

  final String childId;
  final String route;

  static const _version = 1;
  static final _allowedRoute = RegExp(r'^(/exam/[A-Za-z0-9_]+|/vaccinations)$');

  static NotificationPayload? decode(String? raw) {
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw);
      if (json is! Map || json['v'] != _version) return null;
      final child = json['c'];
      final route = json['r'];
      // Nur Ziele, die Erinnerungen haben – fremde Apps könnten sonst beliebige Routen einschleusen.
      return child is String && route is String && _allowedRoute.hasMatch(route)
          ? NotificationPayload(child, route)
          : null;
    } on FormatException {
      return null;
    }
  }

  /// [hash] macht Änderungen an Zeit oder Text erkennbar (dann neu planen).
  static String encode(String childId, String route, int hash) =>
      jsonEncode({'v': _version, 'c': childId, 'r': route, 'h': hash});
}

/// Hält die geplanten Benachrichtigungen mit den Daten im Einklang: plant
/// neu, was sich geändert hat, und entfernt, was nicht mehr gilt. Bereits
/// angezeigte Benachrichtigungen bleiben unberührt.
class NotificationSync {
  new({
    required this.daos,
    required this.scheduler,
    this.planner = const NotificationPlanner(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Daos daos;
  final NotificationScheduler scheduler;
  final NotificationPlanner planner;
  final DateTime Function() _now;

  Future<void>? _running;
  bool _again = false;
  bool _force = false;

  /// Läuft nie doppelt; eine Anfrage während eines Laufs löst genau einen weiteren aus.
  ///
  /// [force]: alles neu planen, auch was laut Plugin schon geplant ist. Dessen Liste
  /// überdauert, was die Alarme des Systems löscht (App-Update, „Beenden erzwingen“) –
  /// deshalb beim Start der App.
  Future<void> resync({bool force = false}) {
    _force |= force;
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<void> _loop() async {
    do {
      _again = false;
      final force = _force;
      _force = false;
      try {
        await _once(force: force);
      } on Object catch (e, s) {
        debugPrint('Erinnerungen planen: $e\n$s');
      }
    } while (_again);
  }

  Future<void> _once({required bool force}) async {
    final settings = daos.settings;
    final ours = [
      for (final p in await scheduler.pending())
        if (NotificationPayload.decode(p.payload) != null) p,
    ];
    final enabled = AppSettings.notifications.decode(await settings.read(AppSettings.notifications.key));
    if (!enabled || !await scheduler.hasPermission()) {
      for (final p in ours) {
        await scheduler.cancel(p.id);
      }
      return;
    }
    final generic = AppSettings.appLock.decode(await settings.read(AppSettings.appLock.key));
    final plan = planner.plan(await _inputs(), now: _now());
    final wanted = <int, NoticeRequest>{};
    for (final n in plan) {
      final text = NotificationTexts.of(n, generic: generic);
      final route = switch (n.target) {
        ExamTarget(:final examId) => Routes.exam(examId),
        VaccinationsTarget() => Routes.vaccinations,
      };
      final hash = NotificationPlanner.stableHash('${n.fireAt.toIso8601String()}|${text.title}|${text.body}|$route');
      wanted[n.id] = NoticeRequest(
        id: n.id,
        fireAt: n.fireAt,
        title: text.title,
        body: text.body,
        payload: NotificationPayload.encode(n.target.childId, route, hash),
      );
    }
    final scheduled = {for (final p in ours) p.id: p.payload};
    for (final id in scheduled.keys) {
      if (!wanted.containsKey(id)) await scheduler.cancel(id);
    }
    for (final r in wanted.values) {
      if (force || scheduled[r.id] != r.payload) await scheduler.schedule(r);
    }
  }

  Future<List<ChildReminderInput>> _inputs() async {
    final settings = daos.settings;
    final vaccinationsEnabled = AppSettings.vaccinations.decode(await settings.read(AppSettings.vaccinations.key));
    final today = _now();
    return [
      for (final child in await daos.children.watchAll().first)
        await () async {
          final exams = await daos.examinations.watchForChild(child.id).first;
          final vaccinations = await daos.vaccinations.watchForChild(child.id).first;
          final appointments = await daos.vaccinationAppointments.watchForChild(child.id).first;
          return ChildReminderInput(
            childId: child.id,
            firstName: child.firstName,
            schedule: const ScheduleCalculator().build(
              birthDate: child.birthDate,
              today: today,
              progress: examProgressOf(exams),
            ),
            plannedTimes: {for (final e in exams) e.examId: e.plannedTime},
            vaccinations: const VaccinationScheduleCalculator().build(
              birthDate: child.birthDate,
              today: today,
              gestationalWeeks: child.gestationalWeeks,
              records: [for (final v in vaccinations) VaccinationRecord(v.date, v.standardVaccine)],
              skipped: decodeSkipped(await settings.read(AppSettings.skippedVaccinations(child.id).key)),
            ),
            vaccinationVisits: [for (final a in appointments) a.toVisit()],
            vaccinationHistory: vaccinations.isNotEmpty,
            vaccinationsEnabled: vaccinationsEnabled,
          );
        }(),
    ];
  }
}

final notificationSyncProvider = Provider<NotificationSync>(
  (ref) => NotificationSync(daos: ref.watch(daosProvider), scheduler: ref.watch(notificationSchedulerProvider)),
);

/// Erinnerungen eingeschaltet und vom System erlaubt?
/// Test-Erinnerung sofort zeigen – damit Eltern sehen, dass Mitteilungen ankommen.
Future<void> showTestNotification(WidgetRef ref) => ref
    .read(notificationSchedulerProvider)
    .showNow(id: NotificationTexts.testId, title: NotificationTexts.testTitle, body: NotificationTexts.testBody);

final notificationPermissionProvider = FutureProvider<bool>(
  (ref) => ref.watch(notificationSchedulerProvider).hasPermission(),
);

/// Erinnerungen ein- oder ausschalten. Beim Einschalten fragt das System nach
/// der Berechtigung; liefert `false`, wenn sie verweigert wurde.
Future<bool> setNotificationsEnabled(WidgetRef ref, {required bool value}) async {
  final scheduler = ref.read(notificationSchedulerProvider);
  if (value && !await scheduler.hasPermission() && !await scheduler.requestPermission()) {
    ref.invalidate(notificationPermissionProvider);
    return false;
  }
  await writeBoolSetting(ref, AppSettings.notifications, value: value);
  ref.invalidate(notificationPermissionProvider);
  await ref.read(notificationSyncProvider).resync();
  return true;
}
