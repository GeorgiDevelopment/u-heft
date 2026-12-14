import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';
import 'package:uheft/features/growth/application/growth_reference.dart';

import 'fake_backup_folder.dart';
import 'fake_notification_scheduler.dart';

/// Vollständige App mit In-Memory-Datenbank für Ablauf-Tests.
class TestApp {
  new _(this.db, this.daos, this.dir, this.files)
    : folder = FakeBackupFolder(Directory('${dir.path}/ordner'), chosen: false),
      env = AppEnvironment(
        db: db,
        daos: daos,
        files: files,
        keys: KeyStore(),
        paths: AppPaths(Directory('${dir.path}/support')..createSync(), Directory('${dir.path}/tmp')..createSync()),
      );

  static Future<TestApp> create() async {
    await initializeDateFormatting('de');
    FlutterSecureStorage.setMockInitialValues({});
    final db = AppDatabase.memory();
    final dir = Directory.systemTemp.createTempSync('uheft_flow');
    return TestApp._(db, Daos(db, Hlc('t')), dir, FileCrypto(Uint8List(32), Directory('${dir.path}/scans')));
  }

  final AppDatabase db;
  final Daos daos;
  final Directory dir;
  final FileCrypto files;

  /// Ordner für Sicherungen (anfangs nicht gewählt).
  final FakeBackupFolder folder;

  /// Benachrichtigungen (anfangs ohne Berechtigung).
  final notifications = FakeNotificationScheduler();
  final AppEnvironment env;

  /// Wachstumsreferenz (Standard: keine – die meisten Tests brauchen keine Kurven).
  GrowthReference? growthReference;

  /// Heute im Test: 4. Oktober 2026.
  static final today = DateTime.utc(2026, 10, 4);

  List<Override> get overrides => [
    daosProvider.overrideWithValue(daos),
    fileCryptoProvider.overrideWithValue(files),
    appEnvironmentProvider.overrideWithValue(env),
    backupFolderProvider.overrideWithValue(folder),
    appVersionProvider.overrideWithValue(() async => 'test'),
    notificationSchedulerProvider.overrideWithValue(notifications),
    todayProvider.overrideWithValue(today),
    growthReferenceProvider.overrideWith((ref) async => growthReference),
  ];

  /// [size]: physische Pixel (Standard: hohes Smartphone-Format, damit Listen
  /// ohne Scrollen sichtbar sind). [textScale]: Schriftgröße der Systemeinstellung.
  Future<void> pump(
    WidgetTester tester, {
    List<Override> extra = const [],
    Size size = const Size(1080, 3200),
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 2.5;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(ProviderScope(overrides: [...overrides, ...extra], child: const UheftApp()));
    await settle(tester);
  }

  /// Datenbank-Streams laufen außerhalb der Fake-Zeit – kurz echte Zeit geben.
  static Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pumpAndSettle();
    }
  }

  /// Für Abläufe mit Datei-IO und Verschlüsselung: echte Zeit geben, bis
  /// [done] erfüllt ist (höchstens ~5 s).
  static Future<void> waitFor(WidgetTester tester, Future<bool> Function() done) async {
    for (var i = 0; i < 50; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
      if (await tester.runAsync(done) ?? false) break;
    }
    await settle(tester);
  }

  Future<Child> addChild(WidgetTester tester) async => (await tester.runAsync(
    () => daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30), sex: 'f'),
  ))!;

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
    dir.deleteSync(recursive: true);
  }
}
