import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/app/router.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';
import 'package:uheft/features/children/data/children_repository.dart';
import 'package:uheft/features/notifications/application/notification_sync.dart';
import 'package:uheft/features/sync/application/sync_providers.dart';

/// Hintergrundaufgaben der laufenden App:
/// - beim Start und Zurückkehren: automatische Sicherung, Erinnerungen neu planen
///   (beim Start alle – App-Updates und „Beenden erzwingen“ löschen die Alarme)
/// - beim Verlassen: automatische Sicherung, damit die Änderungen gleich gesichert sind
/// - nach Datenänderungen (entprellt): Erinnerungen neu planen
/// - Familien-Sync: im Vordergrund lauschen und gekoppelte Handys suchen, im Hintergrund schließen; nach eigenen
///   Änderungen mit sichtbaren Handys abgleichen
/// - Antippen einer Erinnerung: zum Kind und zur Seite springen
class AppLifecycleTasks extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AppLifecycleTasks> createState() => _AppLifecycleTasksState();
}

class _AppLifecycleTasksState extends ConsumerState<AppLifecycleTasks> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<Object?>? _changes;
  StreamSubscription<Object?>? _outbox;
  StreamSubscription<String>? _taps;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: _run,
      onHide: () {
        unawaited(_backup());
        unawaited(ref.read(syncTriggersProvider).pause());
      },
    );
    final scheduler = ref.read(notificationSchedulerProvider);
    _taps = scheduler.taps.listen(_open);
    final db = ref.read(daosProvider).db;
    _changes = db
        .tableUpdates(
          TableUpdateQuery.onAllTables([
            db.children,
            db.examinations,
            db.vaccinations,
            db.vaccinationAppointments,
            db.settings,
          ]),
        )
        .listen((_) {
          _debounce?.cancel();
          _debounce = Timer(const Duration(seconds: 2), _resync);
        });
    _outbox = db
        .tableUpdates(TableUpdateQuery.onTable(db.outbox))
        .listen((_) => ref.read(syncTriggersProvider).changed());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _run(start: true);
      final launch = await scheduler.takeLaunchPayload();
      if (launch != null) await _open(launch);
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _debounce?.cancel();
    unawaited(_changes?.cancel());
    unawaited(_outbox?.cancel());
    unawaited(_taps?.cancel());
    super.dispose();
  }

  void _run({bool start = false}) {
    if (!mounted) return;
    unawaited(_backup());
    _resync(force: start);
    unawaited(ref.read(syncTriggersProvider).resume());
  }

  void _resync({bool force = false}) {
    if (mounted) unawaited(ref.read(notificationSyncProvider).resync(force: force));
  }

  Future<void> _backup() async {
    if (!mounted) return;
    try {
      await ref.read(backupServiceProvider).runIfDue();
    } on Object catch (e) {
      // Fehler landen im Sicherungsstatus; hier nur protokollieren.
      debugPrint('Automatische Sicherung: $e');
    }
  }

  /// Antippen einer Erinnerung: Kind wählen, Übersicht, dann die Seite darüber.
  Future<void> _open(String raw) async {
    final payload = NotificationPayload.decode(raw);
    if (payload == null || !mounted) return;
    final child = await ref.read(childrenRepositoryProvider).byId(payload.childId);
    if (child == null || !mounted) return;
    await ref.read(childrenRepositoryProvider).select(child.id);
    final router = ref.read(routerProvider)..go(Routes.overview);
    if (payload.route != Routes.overview) unawaited(router.push(payload.route));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
