import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/backup/recovery_code.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('sichert beim Start; beim Zurückkehren nicht innerhalb von 10 Minuten', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await tester.runAsync(() => app.env.keys.writeRecoveryCode(RecoveryCode.generate(Random(1))));
    app.folder.chosen = true;

    await app.pump(tester);
    await TestApp.waitFor(tester, () async => app.folder.names.isNotEmpty);
    expect(app.folder.names, hasLength(1));

    await tester.runAsync(() => app.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2)));
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await TestApp.settle(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    expect(app.folder.names, hasLength(1), reason: 'letzte Sicherung ist keine 10 Minuten her');
    await app.dispose(tester);
  });

  testWidgets('ohne eingerichtete Sicherung passiert nichts', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    app.folder.chosen = true;
    await app.pump(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    expect(app.folder.names, isEmpty);
    await app.dispose(tester);
  });
}
