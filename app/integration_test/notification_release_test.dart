// Prüft im Release-Build (R8), dass eine geplante Erinnerung wirklich erscheint:
// planen, warten, in den aktiven Benachrichtigungen nachsehen. Aufruf über
// `tool/ocr_bench.sh notifications` – die Berechtigung erteilt das Skript per adb.
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:uheft/core/notifications/local_notification_scheduler.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Erinnerung erscheint im Release-Build', (tester) async {
    await tester.runAsync(() async {
      final scheduler = LocalNotificationScheduler();
      await scheduler.initialize();
      for (var i = 0; i < 60 && !await scheduler.hasPermission(); i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
      }
      expect(await scheduler.hasPermission(), isTrue, reason: 'Berechtigung fehlt');
      await scheduler.schedule(
        NoticeRequest(
          id: 4343,
          fireAt: DateTime.now().add(const Duration(seconds: 45)),
          title: 'Release-Test',
          body: 'Geplante Erinnerung',
          payload: '{"v":1,"c":"x","r":"/","h":0}',
        ),
      );
      expect((await scheduler.pending()).map((p) => p.id), contains(4343));
      final android = FlutterLocalNotificationsPlugin()
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!;
      var shown = false;
      // Unscharfe Alarme dürfen sich verzögern – bis zu 10 Minuten warten.
      for (var i = 0; i < 120 && !shown; i++) {
        await Future<void>.delayed(const Duration(seconds: 5));
        shown = (await android.getActiveNotifications()).any((n) => n.id == 4343);
      }
      // Das Skript liest das Ergebnis aus dem Log (Release-Builds lassen sich nicht mit flutter drive starten).
      // ignore: avoid_print
      print('NOTIFICATION-RESULT shown=$shown');
      expect(shown, isTrue, reason: 'Erinnerung wurde nicht angezeigt');
    });
  }, timeout: const Timeout(Duration(minutes: 12)));
}
