import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:uheft/core/backup/backup_archive.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/db/daos/settings_dao.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/settings/app_settings.dart';

/// Entpackte und geprüfte Sicherung, bereit zum Austausch.
class StagedRestore {
  const new({required this.manifest, required this.keys, required this.code, this.keepAppLock = false});

  final BackupManifest manifest;
  final DataKeys keys;

  /// `null` bei einer Sicherung ohne Code.
  final RecoveryCode? code;

  /// Die App-Sperre ist auf diesem Gerät an und bleibt es – auch wenn sie in der Sicherung aus war.
  final bool keepAppLock;
}

/// Ersetzt alle Daten durch eine Sicherung – in zwei Schritten:
/// 1. [stage] bei laufender App: entpacken, prüfen, nichts Bestehendes ändern.
/// 2. [commit] bei geschlossener Datenbank (über den Neustart von `AppRoot`):
///    austauschen, Probe-Öffnen inkl. Migration, sonst zurückrollen.
class RestoreService {
  new({required this.paths, required this.keys, this.inBackground = true});

  final AppPaths paths;
  final KeyStore keys;

  /// `false` in Tests: Probe-Öffnen im selben Isolate.
  final bool inBackground;

  /// Braucht die Sicherung einen Wiederherstellungscode?
  Future<bool> needsCode(File file) => BackupArchive.isProtected(file);

  /// Vorschau (Datum, Kinder, Scans) – prüft dabei den Code ([code] `null`: Sicherung ohne Code).
  Future<BackupManifest> inspect(File file, RecoveryCode? code) => _readManifest(file, code?.bytes);

  Future<StagedRestore> stage(File file, RecoveryCode? code, {bool keepAppLock = false}) async {
    final staging = paths.restoreStaging;
    if (staging.existsSync()) await staging.delete(recursive: true);
    await staging.create(recursive: true);
    try {
      // Die Schlüssel bleiben im Speicher – nie als Klartext-Datei auf der Platte.
      final (manifest, kept) = await _extract(file, code?.bytes, staging.path);
      if (manifest.schemaVersion > AppDatabase.currentSchemaVersion) throw const BackupTooNewException();
      final keysJson = kept['keys.json'];
      final database = File(p.join(staging.path, 'db', 'uheft.sqlite'));
      if (keysJson == null || !database.existsSync()) throw const CorruptBackupException('unvollständig');
      final DataKeys dataKeys;
      try {
        dataKeys = DataKeys.fromJson(jsonDecode(utf8.decode(keysJson)) as Map<String, Object?>);
      } on Object catch (e) {
        throw CorruptBackupException('keys.json: $e');
      }
      final version = await _prepareDatabase(database.path, dataKeys.dbPassphrase);
      if (version > AppDatabase.currentSchemaVersion) throw const BackupTooNewException();
      if (version < 1) throw const CorruptBackupException('Datenbank ohne Schema');
      return StagedRestore(manifest: manifest, keys: dataKeys, code: code, keepAppLock: keepAppLock);
    } on Object {
      if (staging.existsSync()) await staging.delete(recursive: true);
      rethrow;
    }
  }

  /// Nur aufrufen, während die Datenbank geschlossen ist.
  Future<StartupNotice> commit(StagedRestore staged) async {
    final journal = paths.restoreJournal(keys);
    try {
      await keys.stashPreviousDataKeys();
      await journal.begin();
      await journal.swap();
      await keys.writeDataKeys(staged.keys);
      // Der eingegebene Code gilt weiter für neue Sicherungen; ohne Code bleibt ein vorhandener bestehen.
      final code = staged.code;
      if (code != null) await keys.writeRecoveryCode(code);
      final db = AppDatabase.openEncryptedFile(paths.database, staged.keys.dbPassphrase, inBackground: inBackground);
      try {
        // Öffnet die Datenbank und führt Migrationen älterer Sicherungen aus.
        await db.customSelect('SELECT count(*) FROM children').get();
        if (staged.keepAppLock) await SettingsDao(db).write(AppSettings.appLock.key, '1');
      } finally {
        await db.close();
      }
      await journal.commit();
      await journal.cleanUp();
      return StartupNotice.restored;
    } on Object catch (e, s) {
      debugPrint('Wiederherstellen fehlgeschlagen: $e\n$s');
      await journal.rollback();
      return StartupNotice.restoreFailed;
    }
  }

  /// Entpackte Sicherung verwerfen (abgebrochen).
  Future<void> discard() async {
    if (paths.restoreStaging.existsSync()) await paths.restoreStaging.delete(recursive: true);
  }
}

// Top-Level, damit die Isolate-Closures nur ihre Argumente mitnehmen.
Future<BackupManifest> _readManifest(File file, List<int>? code) =>
    Isolate.run(() => BackupArchive.readManifest(file, code));

Future<(BackupManifest, Map<String, List<int>>)> _extract(File file, List<int>? code, String target) =>
    Isolate.run(() => BackupArchive.extractKeeping(file, code, Directory(target), const {'keys.json'}));

/// Prüft die Datenbank der Sicherung und entfernt gerätelokale Einstellungen.
Future<int> _prepareDatabase(String path, String passphrase) => Isolate.run(() {
  final int version;
  try {
    version = AppDatabase.verifyEncryptedFile(path, passphrase);
  } on Object catch (e) {
    throw CorruptBackupException('Datenbank: $e');
  }
  if (version >= 1 && version <= AppDatabase.currentSchemaVersion) {
    AppDatabase.deleteSettingsInFile(
      path,
      passphrase,
      AppSettings.deviceLocalKeys,
      prefixes: AppSettings.deviceLocalPrefixes,
    );
  }
  return version;
});
