import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uheft/core/backup/backup_archive.dart';
import 'package:uheft/core/backup/backup_lock.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/features/backup/application/backup_service.dart';
import 'package:uheft/features/backup/application/restore_service.dart';
import 'package:uheft/features/backup/domain/backup_status.dart';

import '../../helpers/fake_backup_folder.dart';
import '../../helpers/file_env.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  final code = RecoveryCode.generate(Random(11));
  final scanBytes = Uint8List.fromList(List.generate(3000, (i) => i % 251));

  setUp(() {
    root = Directory.systemTemp.createTempSync('uheft_backup');
    FlutterSecureStorage.setMockInitialValues({'device_id_v1': 'aaaaaaaaaaaa'});
  });
  tearDown(() => root.deleteSync(recursive: true));

  /// Gerät A mit einem Kind, einem Scan und Einstellungen.
  Future<(AppEnvironment, String fileName, String childId)> deviceA() async {
    final env = await openDevice(devicePaths(root, 'a'));
    final child = await env.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30), sex: 'f');
    final stored = await env.files.store(scanBytes, 'scan.uhf');
    await env.daos.attachments.add(childId: child.id, fileName: stored.fileName, sha256: stored.sha256);
    await env.daos.settings.write(AppSettings.backupStatus.key, 'gerät a');
    await env.daos.settings.write(AppSettings.notifications.key, '1');
    await env.daos.settings.write(AppSettings.skippedVaccinations(child.id).key, '["mmr"]');
    await env.keys.writeRecoveryCode(code);
    return (env, stored.fileName, child.id);
  }

  BackupService service(AppEnvironment env, FakeBackupFolder folder, DateTime Function() now) =>
      BackupService(env: env, folder: folder, lock: BackupLock(), appVersion: () async => '0.4.0+5', now: now);

  /// Erstellt eine Sicherung auf Gerät A und schließt es.
  Future<(File, String fileName, String childId)> backupFromA() async {
    final (env, fileName, childId) = await deviceA();
    final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
    final status = await service(env, folder, () => DateTime(2026, 10, 5, 9, 30)).runToFolder();
    expect(status.problem, isNull);
    await env.dispose();
    return (File('${folder.dir.path}/U-Heft-Sicherung-2026-10-05-0930.uheft'), fileName, childId);
  }

  group('Wiederherstellen', () {
    test('ohne Wiederherstellungscode: nur nach ausdrücklicher Erlaubnis, Wiederherstellen ohne Code', () async {
      final env = await openDevice(devicePaths(root, 'a'));
      await env.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30));
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      final backup = service(env, folder, () => DateTime(2026, 10, 5, 9, 30));
      expect(await backup.isSetUp(), isFalse, reason: 'ohne Code und ohne Erlaubnis keine Sicherung');
      expect(await backup.runIfDue(), isNull);

      await env.daos.settings.write(AppSettings.backupWithoutCode.key, '1');
      expect(await backup.isSetUp(), isTrue);
      expect((await backup.runToFolder()).problem, isNull);
      await env.dispose();
      final file = File('${folder.dir.path}/U-Heft-Sicherung-2026-10-05-0930.uheft');

      FlutterSecureStorage.setMockInitialValues({'device_id_v1': 'bbbbbbbbbbbb'});
      final paths = devicePaths(root, 'b');
      final keys = KeyStore();
      final restore = RestoreService(paths: paths, keys: keys, inBackground: false);
      expect(await restore.needsCode(file), isFalse);
      expect((await restore.inspect(file, null)).childNames, ['Mia']);
      expect(await restore.commit(await restore.stage(file, null)), StartupNotice.restored);
      expect(await keys.recoveryCode(), isNull);

      final restored = await openDevice(paths);
      expect((await restored.daos.children.watchAll().first).single.firstName, 'Mia');
      expect(
        await restored.daos.settings.read(AppSettings.backupWithoutCode.key),
        '1',
        reason: 'die Erlaubnis kommt mit – das neue Gerät sichert weiter',
      );
      await restored.dispose();
    });

    test('mit Code geht der Code vor, auch wenn „ohne Code“ erlaubt ist', () async {
      final (env, _, _) = await deviceA();
      await env.daos.settings.write(AppSettings.backupWithoutCode.key, '1');
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      expect((await service(env, folder, () => DateTime(2026, 10, 5, 9, 30)).runToFolder()).problem, isNull);
      await env.dispose();
      final file = File('${folder.dir.path}/U-Heft-Sicherung-2026-10-05-0930.uheft');
      expect(await BackupArchive.isProtected(file), isTrue);
    });

    test('auf neuem Gerät: Daten, Scans, Schlüssel – Geräte-ID und Gerätestand bleiben', () async {
      final (file, fileName, childId) = await backupFromA();
      expect(file.existsSync(), isTrue);

      // Gerät B: eigener Schlüsselbund.
      FlutterSecureStorage.setMockInitialValues({'device_id_v1': 'bbbbbbbbbbbb'});
      final paths = devicePaths(root, 'b');
      final restore = RestoreService(paths: paths, keys: KeyStore(), inBackground: false);
      final preview = await restore.inspect(file, code);
      expect(preview.childNames, ['Mia']);
      expect(preview.scanCount, 1);

      final staged = await restore.stage(file, code);
      expect(await restore.commit(staged), StartupNotice.restored);

      final env = await openDevice(paths);
      expect((await env.daos.children.watchAll().first).single.firstName, 'Mia');
      expect(await env.files.load(fileName), scanBytes);
      expect(await env.daos.settings.read(AppSettings.backupStatus.key), isNull);
      expect(await env.daos.settings.read(AppSettings.notifications.key), isNull);
      expect(await env.daos.settings.read(AppSettings.skippedVaccinations(childId).key), '["mmr"]');
      expect(await KeyStore().deviceId(), 'bbbbbbbbbbbb');
      expect(await KeyStore().recoveryCode(), code);
      expect(env.notice, StartupNotice.none);
      for (final leftover in [paths.restoreJournalFile, paths.restoreOld, paths.restoreStaging]) {
        expect(leftover.existsSync(), isFalse, reason: leftover.path);
      }
      await env.dispose();
    });

    test('eine eingeschaltete App-Sperre bleibt an, auch wenn sie in der Sicherung aus war', () async {
      final (file, _, _) = await backupFromA();
      FlutterSecureStorage.setMockInitialValues({'device_id_v1': 'bbbbbbbbbbbb'});
      final paths = devicePaths(root, 'b');
      final restore = RestoreService(paths: paths, keys: KeyStore(), inBackground: false);
      final staged = await restore.stage(file, code, keepAppLock: true);
      expect(await restore.commit(staged), StartupNotice.restored);
      final env = await openDevice(paths);
      expect(await env.daos.settings.read(AppSettings.appLock.key), '1');
      await env.dispose();
    });

    test('falscher Code ändert nichts', () async {
      final (file, _, _) = await backupFromA();
      final paths = devicePaths(root, 'b');
      final restore = RestoreService(paths: paths, keys: KeyStore(), inBackground: false);
      final other = RecoveryCode.generate(Random(12));
      await expectLater(restore.inspect(file, other), throwsA(isA<WrongRecoveryCodeException>()));
      await expectLater(restore.stage(file, other), throwsA(isA<WrongRecoveryCodeException>()));
      expect(paths.restoreStaging.existsSync(), isFalse);
      expect(paths.database.existsSync(), isFalse);
    });

    test('Sicherung einer älteren Version wird beim Öffnen migriert', () async {
      // Datenbank wie in 0.1.0–0.2.1 (Schema v1), verschlüsselt.
      final dbKey = Uint8List.fromList(List.generate(32, (i) => i));
      final fileKey = Uint8List.fromList(List.generate(32, (i) => 31 - i));
      final keys = DataKeys(dbKey, fileKey);
      final v1 = File('${root.path}/v1.sqlite');
      sqlite3.open(v1.path)
        ..execute("PRAGMA key = '${keys.dbPassphrase}'")
        ..execute(File('test/fixtures/schema_v1.sql').readAsStringSync())
        ..execute(
          'INSERT INTO children (id, created_at, updated_at, first_name, last_name, birth_date, sex, color_value) '
          "VALUES ('c1', '2026-04-01T00:00:00.000Z', 'h1', 'Ben', '', '2026-03-30T00:00:00.000Z', 'm', 4294099504)",
        )
        ..userVersion = 1
        ..close();
      final file = File('${root.path}/alt.uheft');
      await BackupArchive.write(
        out: file,
        code: code.bytes,
        manifest: BackupManifest(
          createdAt: DateTime.utc(2026, 9, 2),
          appVersion: '0.2.1+3',
          schemaVersion: 1,
          childNames: const ['Ben'],
          scanCount: 0,
        ),
        sources: [
          BackupSource('db/uheft.sqlite', v1),
          BackupSource.bytes('keys.json', Uint8List.fromList(utf8.encode(jsonEncode(keys.toJson())))),
        ],
      );

      final paths = devicePaths(root, 'b');
      final restore = RestoreService(paths: paths, keys: KeyStore(), inBackground: false);
      expect(await restore.commit(await restore.stage(file, code)), StartupNotice.restored);
      final env = await openDevice(paths);
      expect((await env.daos.children.watchAll().first).single.firstName, 'Ben');
      expect(await env.db.select(env.db.vaccinations).get(), isEmpty, reason: 'Tabelle aus v2 existiert');
      await env.dispose();
    });

    test('Sicherung aus einer neueren App-Version wird abgelehnt', () async {
      final keys = DataKeys(Uint8List(32)..fillRange(0, 32, 7), Uint8List(32));
      final future = File('${root.path}/neu.sqlite');
      sqlite3.open(future.path)
        ..execute("PRAGMA key = '${keys.dbPassphrase}'")
        ..execute('CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)')
        ..userVersion = 99
        ..close();
      final file = File('${root.path}/neu.uheft');
      await BackupArchive.write(
        out: file,
        code: code.bytes,
        manifest: BackupManifest(
          createdAt: DateTime.utc(2027),
          appVersion: '9.0.0',
          schemaVersion: 2,
          childNames: const [],
          scanCount: 0,
        ),
        sources: [
          BackupSource('db/uheft.sqlite', future),
          BackupSource.bytes('keys.json', Uint8List.fromList(utf8.encode(jsonEncode(keys.toJson())))),
        ],
      );
      final paths = devicePaths(root, 'b');
      final restore = RestoreService(paths: paths, keys: KeyStore(), inBackground: false);
      await expectLater(restore.stage(file, code), throwsA(isA<BackupTooNewException>()));
      expect(paths.restoreStaging.existsSync(), isFalse);
    });

    test('Fehler beim Austausch rollt zurück – bisherige Daten und Schlüssel bleiben', () async {
      final (file, _, _) = await backupFromA();
      final paths = devicePaths(root, 'b');
      final existing = await openDevice(paths);
      await existing.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2), sex: 'm');
      await existing.dispose();

      final restore = RestoreService(paths: paths, keys: KeyStore(), inBackground: false);
      final staged = await restore.stage(file, code);
      // Gestagte Datenbank nachträglich beschädigen → Probe-Öffnen scheitert.
      File('${paths.restoreStaging.path}/db/uheft.sqlite').writeAsBytesSync(List.filled(4096, 1));
      expect(await restore.commit(staged), StartupNotice.restoreFailed);

      final env = await openDevice(paths);
      expect((await env.daos.children.watchAll().first).single.firstName, 'Ben');
      expect(paths.restoreJournalFile.existsSync(), isFalse);
      await env.dispose();
    });

    test('Abbruch mitten im Austausch wird beim nächsten Start zurückgerollt', () async {
      final (file, _, _) = await backupFromA();
      final paths = devicePaths(root, 'b');
      final existing = await openDevice(paths);
      await existing.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2), sex: 'm');
      await existing.dispose();

      final keys = KeyStore();
      final staged = await RestoreService(paths: paths, keys: keys, inBackground: false).stage(file, code);
      // Wie commit(), aber die App „stirbt“ nach dem Tausch der Dateien und Schlüssel.
      final journal = paths.restoreJournal(keys);
      await keys.stashPreviousDataKeys();
      await journal.begin();
      await journal.swap();
      await keys.writeDataKeys(staged.keys);

      final env = await openDevice(paths);
      expect(env.notice, StartupNotice.restoreRolledBack);
      expect((await env.daos.children.watchAll().first).single.firstName, 'Ben');
      expect(paths.restoreOld.existsSync(), isFalse);
      await env.dispose();
    });
  });

  group('Automatische Sicherung', () {
    test('nur eingerichtet und nach Änderungen, höchstens alle 10 Minuten', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      var now = DateTime(2026, 10, 5, 9);
      final backups = service(env, folder, () => now);

      expect(await backups.runIfDue(), isNotNull, reason: 'erste Sicherung');
      now = now.add(const Duration(minutes: 2));
      await env.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2), sex: 'm');
      expect(await backups.runIfDue(), isNull, reason: 'keine 10 Minuten her');
      now = now.add(const Duration(minutes: 10));
      expect(await backups.runIfDue(), isNotNull, reason: 'Änderung und 10 Minuten');
      now = now.add(const Duration(days: 2));
      expect(await backups.runIfDue(), isNull, reason: 'nichts geändert');
      expect(env.paths.backupTemp.listSync(), isEmpty, reason: 'keine Reste im Temp-Verzeichnis');
      await env.dispose();
    });

    test('es bleiben die drei neuesten und die letzte der beiden Vorwochen', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      var now = DateTime(2026, 10, 5, 9);
      final backups = service(env, folder, () => now);
      expect(await backups.runIfDue(), isNotNull);
      // 05.10.2026 ist ein Montag; täglich eine Sicherung bis Samstag, 24.10.
      for (var i = 0; i < 19; i++) {
        now = now.add(const Duration(days: 1));
        await env.daos.settings.write('feature_vaccinations', i.isEven ? '0' : '1');
        expect(await backups.runIfDue(), isNotNull);
      }
      expect(folder.names, [
        'U-Heft-Sicherung-2026-10-11-0900.uheft',
        'U-Heft-Sicherung-2026-10-18-0900.uheft',
        'U-Heft-Sicherung-2026-10-22-0900.uheft',
        'U-Heft-Sicherung-2026-10-23-0900.uheft',
        'U-Heft-Sicherung-2026-10-24-0900.uheft',
      ]);
      await env.dispose();
    });

    test('gerätelokale Einstellungen lösen keine Sicherung aus', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      var now = DateTime(2026, 10, 5, 9);
      final backups = service(env, folder, () => now);
      await backups.runToFolder();
      now = now.add(const Duration(days: 2));
      await env.daos.settings.write(AppSettings.notificationsOfferDismissed.key, '1');
      await env.daos.settings.write('selected_child', 'x');
      expect(await backups.runIfDue(), isNull);
      await env.dispose();
    });

    test('ohne Code oder Ordner passiert nichts', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'), chosen: false);
      expect(await service(env, folder, DateTime.now).runIfDue(), isNull);
      await env.keys.deleteRecoveryCode();
      folder.chosen = true;
      expect(await service(env, folder, DateTime.now).runIfDue(), isNull);
      expect(folder.names, isEmpty);
      await env.dispose();
    });

    test('Ordner nicht erreichbar: Hinweis, letzter Stand bleibt, Neuversuch nach einer Stunde', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      var now = DateTime(2026, 10, 5, 9);
      final backups = service(env, folder, () => now);
      final first = await backups.runToFolder();

      folder.unavailable = true;
      now = now.add(const Duration(days: 2));
      await env.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2), sex: 'm');
      final failed = await backups.runIfDue();
      expect(failed?.problem, BackupProblem.folderUnavailable);
      expect(failed?.lastAt, first.lastAt);
      now = now.add(const Duration(minutes: 30));
      expect(await backups.runIfDue(), isNull, reason: 'kein Dauer-Neuversuch');
      folder.unavailable = false;
      now = now.add(const Duration(minutes: 31));
      expect((await backups.runIfDue())?.problem, isNull, reason: 'nach einer Stunde wieder');
      expect(env.paths.backupTemp.listSync(), isEmpty);
      await env.dispose();
    });

    test('Fehler schon beim Prüfen des Ordners: Hinweis statt stillem Ausfall', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      var now = DateTime(2026, 10, 5, 9);
      final backups = service(env, folder, () => now);
      await backups.runToFolder();

      folder.throwOnCurrent = true;
      now = now.add(const Duration(days: 1));
      await env.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2), sex: 'm');
      final failed = await backups.runIfDue();
      expect(failed?.problem, BackupProblem.folderUnavailable);
      expect((await backups.status()).problem, BackupProblem.folderUnavailable, reason: 'im Status gespeichert');

      folder.throwOnCurrent = false;
      now = now.add(const Duration(hours: 2));
      expect((await backups.runIfDue())?.problem, isNull, reason: 'Neuversuch nach einer Stunde');
      expect(folder.names, hasLength(2));
      await env.dispose();
    });

    test('zeigt, ob seit der letzten Sicherung etwas geändert wurde', () async {
      final (env, _, _) = await deviceA();
      final folder = FakeBackupFolder(Directory('${root.path}/ordner'));
      final backups = service(env, folder, () => DateTime(2026, 10, 5, 9));
      expect(await backups.isUpToDate(), isFalse, reason: 'noch nie gesichert');
      await backups.runToFolder();
      expect(await backups.isUpToDate(), isTrue);
      await env.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025, 1, 2), sex: 'm');
      expect(await backups.isUpToDate(), isFalse);
      await env.dispose();
    });

    test('hängender Speicheranbieter: Zeitlimit, Sperre wird wieder frei', () async {
      final (env, _, _) = await deviceA();
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      const channel = MethodChannel('de.georgidevelopment.uheft/backup_folder');
      var hang = true;
      final written = <String>[];
      Future<Object?> handler(MethodCall call) async {
        switch (call.method) {
          case 'current':
            return {'name': 'Cloud'};
          case 'write':
            if (hang) await Completer<void>().future;
            written.add((call.arguments as Map)['name'] as String);
          case 'list':
            return [
              for (final n in written) {'name': n, 'size': 1},
            ];
        }
        return null;
      }

      messenger.setMockMethodCallHandler(channel, handler);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final lock = BackupLock();
      var now = DateTime(2026, 10, 5, 9);
      final backups = BackupService(
        env: env,
        folder: const PlatformBackupFolder(
          timeout: Duration(milliseconds: 200),
          writeTimeout: Duration(milliseconds: 200),
        ),
        lock: lock,
        appVersion: () async => '0.4.0+5',
        now: () => now,
      );

      final failed = await backups.runToFolder();
      expect(failed.problem, BackupProblem.folderUnavailable);
      expect(lock.isBusy, isFalse);

      hang = false;
      now = now.add(const Duration(hours: 2));
      expect((await backups.runIfDue())?.problem, isNull);
      expect(written, hasLength(1));
      await env.dispose();
    });
  });
}
