import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/features/notifications/application/notification_sync.dart';

import '../../helpers/fake_notification_scheduler.dart';

void main() {
  late AppDatabase db;
  late Daos daos;
  late FakeNotificationScheduler scheduler;
  late NotificationSync sync;
  final now = DateTime(2026, 10, 4, 12);

  setUp(() async {
    db = AppDatabase.memory();
    daos = Daos(db, Hlc('t'));
    scheduler = FakeNotificationScheduler(permission: true);
    sync = NotificationSync(daos: daos, scheduler: scheduler, now: () => now);
    await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30), sex: 'f');
  });
  tearDown(() => db.close());

  Future<void> enable() => daos.settings.write(AppSettings.notifications.key, '1');

  test('aus oder ohne Berechtigung: nichts geplant, Bestehendes entfernt', () async {
    await sync.resync();
    expect(scheduler.scheduled, isEmpty);

    await enable();
    await sync.resync();
    expect(scheduler.scheduled, isNotEmpty);

    scheduler.permission = false;
    await sync.resync();
    expect(scheduler.scheduled, isEmpty);
  });

  test('plant mit Kind, Route und Detailtext; Ziel ist die Untersuchung', () async {
    await enable();
    await sync.resync();
    final u6 = scheduler.scheduled.values.firstWhere((r) => r.title == 'U6 für Mia');
    expect(u6.fireAt, DateTime(2026, 12, 30, 9));
    final payload = NotificationPayload.decode(u6.payload)!;
    expect(payload.route, Routes.exam('U6'));
    expect(payload.childId, (await daos.children.watchAll().first).single.id);
  });

  test('Abgleich: Unverändertes bleibt, Erledigtes verschwindet', () async {
    await enable();
    await sync.resync();
    final before = Map.of(scheduler.scheduled);
    scheduler.cancelled.clear();
    await sync.resync();
    expect(scheduler.cancelled, isEmpty, reason: 'nichts geändert');
    expect(scheduler.scheduled.keys, before.keys);

    final child = (await daos.children.watchAll().first).single;
    final exam = await daos.examinations.ensure(child.id, 'U6');
    await daos.examinations.save(exam.copyWith(performedDate: Value(DateTime.utc(2027, 1, 5))));
    await sync.resync();
    expect(scheduler.scheduled.values.where((r) => r.title == 'U6 für Mia'), isEmpty);
  });

  test('beim Start alles neu planen – App-Updates löschen die Alarme des Systems', () async {
    await enable();
    await sync.resync();
    scheduler.scheduleCalls = 0;
    await sync.resync();
    expect(scheduler.scheduleCalls, 0, reason: 'Abgleich lässt Unverändertes in Ruhe');
    await sync.resync(force: true);
    expect(scheduler.scheduleCalls, scheduler.scheduled.length);
  });

  test('Payload: nur Routen zu Untersuchungen und Impfungen', () {
    expect(NotificationPayload.decode(NotificationPayload.encode('c', Routes.exam('U7a'), 1))?.route, '/exam/U7a');
    expect(NotificationPayload.decode(NotificationPayload.encode('c', Routes.vaccinations, 1)), isNotNull);
    expect(NotificationPayload.decode(NotificationPayload.encode('c', '/settings/backup-code', 1)), isNull);
    expect(NotificationPayload.decode('{"v":1,"c":"c","r":"/exam/../settings"}'), isNull);
  });

  test('App-Sperre: neutrale Texte ohne Namen', () async {
    await enable();
    await daos.settings.write(AppSettings.appLock.key, '1');
    await sync.resync();
    expect(scheduler.scheduled, isNotEmpty);
    for (final r in scheduler.scheduled.values) {
      expect('${r.title} ${r.body}', isNot(contains('Mia')));
      expect(r.body, 'Neue Erinnerung im U-Heft');
    }
  });

  test('fremde Benachrichtigungen bleiben unberührt', () async {
    await scheduler.schedule(NoticeRequest(id: 1, fireAt: DateTime(2027), title: 'x', body: 'y', payload: 'fremd'));
    await sync.resync();
    expect(scheduler.scheduled.containsKey(1), isTrue);
  });
}
