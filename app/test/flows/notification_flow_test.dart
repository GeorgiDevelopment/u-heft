import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/features/notifications/application/notification_sync.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('Angebot in der Übersicht: Einschalten fragt nach der Berechtigung und plant', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);

    expect(find.text('Erinnerungen'), findsOneWidget);
    await tester.tap(find.text('Einschalten'));
    await TestApp.waitFor(tester, () async => app.notifications.scheduled.isNotEmpty);

    expect(app.notifications.requests, 1);
    expect(app.notifications.scheduled.values.any((r) => r.title.endsWith('für Mia')), isTrue);
    expect(find.text('Einschalten'), findsNothing, reason: 'Angebot verschwindet');
    await app.dispose(tester);
  });

  testWidgets('Einstellungen: Test-Erinnerung erscheint sofort', (tester) async {
    final app = await TestApp.create();
    app.notifications.permission = true;
    await app.addChild(tester);
    await tester.runAsync(() => app.daos.settings.write(AppSettings.notifications.key, '1'));
    await app.pump(tester);
    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.settings));
    await TestApp.settle(tester);
    await tester.tap(find.text('Test-Erinnerung senden'));
    await TestApp.settle(tester);
    expect(app.notifications.shown, ['So sehen Erinnerungen aus.']);
    await app.dispose(tester);
  });

  testWidgets('verweigerte Berechtigung: Hinweis, nichts geplant', (tester) async {
    final app = await TestApp.create();
    app.notifications.grantOnRequest = false;
    await app.addChild(tester);
    await app.pump(tester);
    await tester.tap(find.text('Einschalten'));
    await TestApp.settle(tester);
    expect(find.textContaining('Systemeinstellungen'), findsOneWidget);
    expect(app.notifications.scheduled, isEmpty);
    await app.dispose(tester);
  });

  testWidgets('Antippen öffnet die Untersuchung des richtigen Kindes', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    final ben = (await tester.runAsync(
      () => app.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2)),
    ))!;
    await app.pump(tester);

    app.notifications.tap(NotificationPayload.encode(ben.id, Routes.exam('U7'), 0));
    await TestApp.waitFor(tester, () async => find.text('U7 · 21.–24. Lebensmonat').evaluate().isNotEmpty);
    expect(find.text('U7 · 21.–24. Lebensmonat'), findsOneWidget);
    expect(await tester.runAsync(() => app.daos.settings.read('selected_child')), ben.id);
    await app.dispose(tester);
  });
}
