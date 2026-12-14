import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:uheft/core/backup/backup_archive.dart';
import 'package:uheft/core/backup/backup_folder.dart';
import 'package:uheft/core/backup/backup_lock.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/features/backup/domain/backup_status.dart';

/// Erstellt Sicherungen – verschlüsselt mit dem Wiederherstellungscode oder, wenn
/// ausdrücklich erlaubt, ohne Code: als Datei zum Teilen oder automatisch in den
/// gewählten Ordner (nach Änderungen, beim Verlassen und Öffnen der App).
class BackupService {
  new({required this.env, required this.folder, required this.lock, required this.appVersion, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppEnvironment env;
  final BackupFolder folder;
  final BackupLock lock;
  final Future<String> Function() appVersion;
  final DateTime Function() _now;

  /// So viele neueste Sicherungen bleiben im Ordner – dazu je die letzte der
  /// [keepWeeks] Kalenderwochen davor, falls versehentlich gelöschte Daten erst später auffallen.
  static const keep = 3;
  static const keepWeeks = 2;

  /// Mindestabstand automatischer Sicherungen (Wechsel zwischen Apps löst sonst jedes Mal eine aus).
  static const minInterval = Duration(minutes: 10);

  /// Nach einem Fehler (Ordner nicht erreichbar, Speicher voll) erst dann wieder versuchen.
  static const retryAfterProblem = Duration(hours: 1);
  static final _ownFile = RegExp(r'^U-Heft-Sicherung-(\d{4})-(\d{2})-(\d{2})-\d{4}\.uheft$');

  /// Dateiname, sortierbar: `U-Heft-Sicherung-2026-10-05-0930.uheft`.
  static String fileNameFor(DateTime local) {
    String two(int v) => v.toString().padLeft(2, '0');
    return 'U-Heft-Sicherung-${local.year}-${two(local.month)}-${two(local.day)}-'
        '${two(local.hour)}${two(local.minute)}.${BackupArchive.fileExtension}';
  }

  Future<BackupStatus> status() async =>
      BackupStatus.decode(await env.daos.settings.read(AppSettings.backupStatus.key));

  /// Sicherungsdatei im temporären Verzeichnis – der Aufrufer teilt und löscht sie.
  Future<File> createFile() => lock.run(_createFile);

  /// Sichert jetzt in den gewählten Ordner und räumt alte Sicherungen auf.
  Future<BackupStatus> runToFolder() => lock.run(_runToFolder);

  /// Beim Öffnen, Fortsetzen und Verlassen der App: sichert nur, wenn eingerichtet,
  /// etwas geändert und die letzte Sicherung mindestens [minInterval] her ist.
  ///
  /// Fehler schon beim Prüfen (Ordner nicht erreichbar, Schlüsselbund) landen wie beim Sichern im Status – sonst
  /// bliebe die automatische Sicherung still aus.
  Future<BackupStatus?> runIfDue() async {
    if (lock.isBusy) return null;
    final status = await this.status();
    final now = _now();
    final problemAt = status.problemAt;
    if (problemAt != null && now.difference(problemAt) < retryAfterProblem) return null;
    final lastAt = status.lastAt;
    if (lastAt != null && now.difference(lastAt) < minInterval) return null;
    try {
      if (!await isSetUp() || await folder.current() == null) return null;
      if (status.marker == await _marker()) return null;
    } on Object catch (e, s) {
      debugPrint('Automatische Sicherung nicht geprüft: $e\n$s');
      final failed = status.failed(_problemFor(e), _now());
      await env.daos.settings.write(AppSettings.backupStatus.key, failed.encode());
      return failed;
    }
    return await runToFolder();
  }

  /// Seit der letzten Sicherung nichts geändert.
  Future<bool> isUpToDate() async {
    final marker = (await status()).marker;
    return marker != null && marker == await _marker();
  }

  /// Code eingerichtet oder Sicherung ohne Code ausdrücklich erlaubt.
  Future<bool> isSetUp() async => await env.keys.recoveryCode() != null || await _withoutCode();

  Future<bool> _withoutCode() async =>
      AppSettings.backupWithoutCode.decode(await env.daos.settings.read(AppSettings.backupWithoutCode.key));

  Future<BackupStatus> _runToFolder() async {
    // Marke vor dem Sichern: Änderungen währenddessen lösen die nächste Sicherung aus.
    final marker = await _marker();
    var status = await this.status();
    try {
      if (await folder.current() == null) throw const BackupFolderUnavailableException('kein Ordner gewählt');
      final file = await _createFile();
      try {
        await folder.write(p.basename(file.path), file);
      } finally {
        if (file.existsSync()) await file.delete();
      }
      await _rotate();
      status = status.succeeded(_now(), marker);
    } on Object catch (e, s) {
      if (e is! BackupFolderUnavailableException) debugPrint('Sicherung fehlgeschlagen: $e\n$s');
      status = status.failed(_problemFor(e), _now());
    }
    await env.daos.settings.write(AppSettings.backupStatus.key, status.encode());
    return status;
  }

  Future<File> _createFile() async {
    final code = await env.keys.recoveryCode();
    if (code == null && !await _withoutCode()) throw StateError('Kein Wiederherstellungscode eingerichtet.');
    final paths = env.paths;
    final work = Directory(p.join(paths.backupTemp.path, 'snapshot'));
    if (work.existsSync()) await work.delete(recursive: true);
    await work.create(recursive: true);
    try {
      final keys = await env.keys.dataKeys();
      final snapshot = File(p.join(work.path, 'uheft.sqlite'));
      final scans = await env.db.snapshotTo(snapshot);
      final schemaVersion = await _verify(snapshot.path, keys.dbPassphrase);
      final children = await env.daos.children.watchAll().first;
      final createdAt = _now();
      final manifest = BackupManifest(
        createdAt: createdAt,
        appVersion: await appVersion(),
        schemaVersion: schemaVersion,
        childNames: [for (final c in children) c.firstName],
        scanCount: scans.length,
      );
      final out = File(p.join(paths.backupTemp.path, fileNameFor(createdAt)));
      await _write(out, code?.bytes, manifest, [
        BackupSource('db/uheft.sqlite', snapshot),
        BackupSource.bytes('keys.json', Uint8List.fromList(utf8.encode(jsonEncode(keys.toJson())))),
        for (final name in scans) BackupSource('scans/$name', File(p.join(paths.scans.path, name))),
      ]);
      return out;
    } finally {
      if (work.existsSync()) await work.delete(recursive: true);
    }
  }

  Future<void> _rotate() async {
    final own = (await folder.list()).map((e) => e.name).where(_ownFile.hasMatch).toList()
      ..sort((a, b) => b.compareTo(a));
    // Kalenderwoche als fortlaufende Nummer (Wochenbeginn Montag).
    int week(String name) {
      final m = _ownFile.firstMatch(name)!;
      final day = DateTime.utc(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
      return day.difference(DateTime.utc(2024)).inDays ~/ 7; // 01.01.2024 war ein Montag.
    }

    if (own.isEmpty) return;
    final current = week(own.first);
    final weekly = <int, String>{};
    for (final name in own.skip(keep)) {
      final w = week(name);
      if (w < current && w >= current - keepWeeks) weekly.putIfAbsent(w, () => name);
    }
    for (final name in own.skip(keep)) {
      if (!weekly.containsValue(name)) await folder.delete(name);
    }
  }

  /// Datenstand: letzte Änderung plus alle Einstellungen, die zu den Daten
  /// gehören (nicht die gerätelokalen und nicht das gerade gewählte Kind).
  Future<String> _marker() async {
    final seq = await env.daos.outbox.maxSeq();
    final settings = await env.daos.settings.readAll();
    final relevant =
        settings.entries
            .where((e) => !AppSettings.isDeviceLocal(e.key) && e.key != 'selected_child')
            .map((e) => '${e.key}=${e.value}')
            .toList()
          ..sort();
    final hash = await Sha256().hash(utf8.encode(relevant.join('\n')));
    return '$seq:${base64Url.encode(hash.bytes.sublist(0, 12))}';
  }

  static BackupProblem _problemFor(Object e) => switch (e) {
    BackupFolderUnavailableException() => BackupProblem.folderUnavailable,
    FileSystemException() when _isDiskFull(e) => BackupProblem.storageFull,
    _ => BackupProblem.failed,
  };

  static bool _isDiskFull(FileSystemException e) {
    final code = e.osError?.errorCode;
    return code == 28 /* ENOSPC */ || code == 112 /* Windows */;
  }
}

// Top-Level, damit die Isolate-Closures nur ihre Argumente mitnehmen.
Future<int> _verify(String path, String passphrase) =>
    Isolate.run(() => AppDatabase.verifyEncryptedFile(path, passphrase));

Future<void> _write(File out, List<int>? code, BackupManifest manifest, List<BackupSource> sources) =>
    Isolate.run(() => BackupArchive.write(out: out, code: code, manifest: manifest, sources: sources));
