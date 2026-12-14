import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app_root.dart';
import 'package:uheft/core/backup/backup_lock.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';
import 'package:uheft/features/backup/application/backup_service.dart';
import 'package:uheft/features/growth/application/growth_reference.dart';

import '../helpers/fake_backup_folder.dart';
import '../helpers/fake_notification_scheduler.dart';
import '../helpers/file_env.dart';
import '../helpers/test_app.dart';

void main() {
  testWidgets('Sicherung einrichten: Code bestätigen, Ordner wählen, gesichert', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);
    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.settings));
    await TestApp.settle(tester);

    await tester.scrollUntilVisible(find.text('Sicherung einrichten'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Sicherung einrichten'));
    await TestApp.settle(tester);
    expect(find.text('Wiederherstellungscode'), findsOneWidget);

    final groups = tester
        .widgetList<Text>(find.descendant(of: find.byType(Wrap), matching: find.byType(Text)))
        .map((t) => t.data!)
        .toList();
    expect(groups, hasLength(6));
    await tester.tap(find.text('Ich habe den Code notiert'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), groups.last.toLowerCase());
    await tester.pump();
    await tester.tap(find.text('Code speichern'));
    // Speichern → Ordner wählen (Fake) → erste Sicherung (Datei-IO und Isolate).
    await _pumpReal(tester, until: () => find.textContaining('Letzte Sicherung:').evaluate().isNotEmpty);

    expect(await app.env.keys.recoveryCode(), RecoveryCode.parse(groups.join()));
    expect(app.folder.names.single, startsWith('U-Heft-Sicherung-'));
    expect(find.textContaining('Letzte Sicherung:'), findsOneWidget);
    expect(find.text('Testordner'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Ohne Wiederherstellungscode: erst nach Häkchen, dann gesichert und als ungeschützt markiert', (
    tester,
  ) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);
    unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push(Routes.settings));
    await TestApp.settle(tester);

    await tester.scrollUntilVisible(find.text('Sicherung einrichten'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Sicherung einrichten'));
    await TestApp.settle(tester);
    await tester.tap(find.text('Ohne Wiederherstellungscode sichern'));
    await TestApp.settle(tester);
    final confirm = find.widgetWithText(FilledButton, 'Ohne Code sichern');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull, reason: 'erst nach dem Häkchen');
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.byType(Checkbox)));
    await tester.pump();
    await tester.tap(confirm);
    await _pumpReal(tester, until: () => find.textContaining('Letzte Sicherung:').evaluate().isNotEmpty);

    expect(await tester.runAsync(app.env.keys.recoveryCode), isNull);
    expect(app.folder.names.single, startsWith('U-Heft-Sicherung-'));
    expect(find.text('Ohne Wiederherstellungscode'), findsOneWidget);
    expect(find.text('Code einrichten'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Wiederherstellen aus dem Onboarding ersetzt die Daten und startet neu', (tester) async {
    await initializeDateFormatting('de');
    final root = Directory.systemTemp.createTempSync('uheft_restore_flow');
    addTearDown(() => root.deleteSync(recursive: true));
    final code = RecoveryCode.generate(Random(5));

    // Gerät A: Kind anlegen und sichern.
    FlutterSecureStorage.setMockInitialValues({});
    final file = (await tester.runAsync(() async {
      final env = await openDevice(devicePaths(root, 'a'));
      await env.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30), sex: 'f');
      await env.keys.writeRecoveryCode(code);
      final backup = await BackupService(
        env: env,
        folder: FakeBackupFolder(Directory('${root.path}/ordner')),
        lock: BackupLock(),
        appVersion: () async => 'test',
      ).createFile();
      await env.dispose();
      return backup;
    }))!;

    // Gerät B: frisch installiert.
    FlutterSecureStorage.setMockInitialValues({});
    final paths = devicePaths(root, 'b');
    final folder = FakeBackupFolder(Directory('${root.path}/b-ordner'))..fileToImport = file;
    tester.view
      ..physicalSize = const Size(1080, 3200)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      AppRoot(
        open: () => openDevice(paths),
        overrides: [
          backupFolderProvider.overrideWithValue(folder),
          todayProvider.overrideWithValue(TestApp.today),
          growthReferenceProvider.overrideWith((ref) async => null),
          appVersionProvider.overrideWithValue(() async => 'test'),
          notificationSchedulerProvider.overrideWithValue(FakeNotificationScheduler()),
        ],
      ),
    );
    await _pumpReal(tester);
    await tester.tap(find.text('Aus Sicherung wiederherstellen'));
    await _pumpReal(tester);
    await tester.tap(find.text('Wählen'));
    await _pumpReal(tester);
    await tester.enterText(find.byType(TextField), code.display);
    await tester.tap(find.text('Prüfen'));
    await _pumpReal(tester, until: () => find.text('Mia').evaluate().isNotEmpty);
    expect(find.text('Mia'), findsOneWidget);

    await tester.tap(find.text('Wiederherstellen').last);
    await _pumpReal(tester, until: () => find.text('Sicherung wiederhergestellt.').evaluate().isNotEmpty);
    expect(find.text('Sicherung wiederhergestellt.'), findsOneWidget);
    expect(find.textContaining('Mia'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpReal(tester);
  });
}

/// Datei-IO, Isolates und Drifts verzögertes Aufräumen brauchen echte Zeit und
/// vorrückende Fake-Zeit.
///
/// Mit [until] wird gepumpt, bis die Bedingung gilt – begrenzt durch eine Frist in
/// echter Zeit statt einer festen Rundenzahl: Unter Last (paralleler Build, Emulator)
/// dauert die Sicherung mehrere Sekunden, und ein stilles Weiterlaufen nach Ablauf
/// führte zu irreführenden Folgefehlern (`Bad state: No element`).
Future<void> _pumpReal(WidgetTester tester, {bool Function()? until}) async {
  final watch = Stopwatch()..start();
  for (var i = 0; ; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await tester.pump(const Duration(milliseconds: 100));
    if (until == null ? i >= 8 : until()) break;
    if (watch.elapsed > _realTimeout) fail('Bedingung nach ${_realTimeout.inSeconds} s echter Zeit nicht erreicht.');
  }
  await tester.pump(const Duration(milliseconds: 500));
}

const _realTimeout = Duration(seconds: 60);
