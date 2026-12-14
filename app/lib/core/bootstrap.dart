import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uheft/core/backup/restore_journal.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/sync/hlc.dart';

/// Alle Orte, an denen die App Daten ablegt.
class AppPaths {
  const new(this.support, this.temp, {this.osTemp});

  /// App-Verzeichnis („Application Support“ bzw. `files/`).
  final Directory support;

  /// Zwischenablage für Sicherungsdateien und Importe.
  final Directory temp;

  /// Nur iOS: `tmp/` der App. Dort legen Kamera, Fotoauswahl und Texterkennung ihre
  /// unverschlüsselten Zwischenbilder ab – [temp] ist unter iOS `Library/Caches`.
  final Directory? osTemp;

  static Future<AppPaths> resolve() async => AppPaths(
    await getApplicationSupportDirectory(),
    await getTemporaryDirectory(),
    osTemp: Platform.isIOS ? Directory.systemTemp : null,
  );

  File get database => File(p.join(support.path, 'uheft.sqlite'));
  Directory get scans => Directory(p.join(support.path, 'scans'));

  /// Entpackte, geprüfte Sicherung vor dem Austausch.
  Directory get restoreStaging => Directory(p.join(support.path, 'restore_staging'));

  /// Bisherige Daten während des Austauschs – für das Zurückrollen.
  Directory get restoreOld => Directory(p.join(support.path, 'restore_old'));
  File get restoreJournalFile => File(p.join(support.path, 'restore.json'));

  Directory get backupTemp => Directory(p.join(temp.path, 'backup'));

  /// Unlesbare Daten verwerfen (siehe [DataKeysMissingException]): Datenbank samt
  /// Begleitdateien und Scans. Danach beginnt die App neu, z. B. mit einer Wiederherstellung.
  Future<void> discardData() async {
    for (final suffix in ['', '-wal', '-shm', '-journal']) {
      final f = File('${database.path}$suffix');
      if (f.existsSync()) await f.delete();
    }
    if (scans.existsSync()) await scans.delete(recursive: true);
  }

  RestoreJournal restoreJournal(KeyStore keys) => RestoreJournal(
    journal: restoreJournalFile,
    database: database,
    scans: scans,
    old: restoreOld,
    staging: restoreStaging,
    keys: keys,
  );
}

/// Geöffnete Datenbank mit allem, was daran hängt. Lebt bis zum nächsten
/// Neustart der App-Oberfläche (z. B. nach einer Wiederherstellung).
class AppEnvironment {
  const new({
    required this.db,
    required this.daos,
    required this.files,
    required this.keys,
    required this.paths,
    this.notice = StartupNotice.none,
  });

  final AppDatabase db;
  final Daos daos;
  final FileCrypto files;
  final KeyStore keys;
  final AppPaths paths;

  /// Hinweis aus dem Start (z. B. abgebrochene Wiederherstellung zurückgerollt).
  final StartupNotice notice;

  Future<void> dispose() => db.close();
}

/// Was der Nutzer nach einem Neustart der Oberfläche erfahren soll.
enum StartupNotice { none, restored, restoreFailed, restoreRolledBack }

/// Unverschlüsselte Zwischendateien entfernen, die nach einem Abbruch liegen bleiben:
/// Geteiltes sofort – PDFs (Druck-Plugin: Android `share/`, iOS direkt in `tmp/`) und
/// Kopien zum Teilen (`share_plus/`) –, alles andere (Fotos aus Kamera und Galerie,
/// Zuschnitte) nach einem Tag – eine laufende Aufnahme überdauert so einen Neustart.
Future<void> cleanTemp(Directory temp, {DateTime? now}) async {
  if (!temp.existsSync()) return;
  final limit = (now ?? DateTime.now()).subtract(const Duration(days: 1));
  bool shared(FileSystemEntity e) => e is Directory
      ? const {'share', 'share_plus', 'share_pdf'}.contains(p.basename(e.path))
      : p.extension(e.path) == '.pdf';
  for (final entity in temp.listSync(followLinks: false)) {
    try {
      if (shared(entity) || entity.statSync().modified.isBefore(limit)) {
        await entity.delete(recursive: true);
      }
    } on FileSystemException {
      // Wird gerade benutzt oder ist schon weg – beim nächsten Start wieder.
    }
  }
}

/// Scan-Dateien löschen, zu denen es keinen Eintrag mehr gibt (z. B. von
/// entfernten Kindern oder nach einem Abbruch zwischen Datenbank und Datei).
/// Nur beim Start aufrufen – ein laufender Scan legt die Datei vor dem Eintrag an.
Future<void> removeOrphanScans(AppDatabase db, Directory scans) async {
  if (!scans.existsSync()) return;
  final known = (await db.select(db.attachments).get()).map((a) => a.fileName).toSet();
  for (final entity in scans.listSync(followLinks: false)) {
    if (entity is! File || p.extension(entity.path) != '.uhf' || known.contains(p.basename(entity.path))) continue;
    try {
      await entity.delete();
    } on FileSystemException {
      // Beim nächsten Start wieder.
    }
  }
}

/// Datenbank vorhanden, Schlüssel nicht – z. B. nach einer Übertragung durch das
/// Betriebssystem. Ohne Schlüssel sind die Daten nicht lesbar; ein neuer Schlüssel
/// würde sie endgültig unbrauchbar machen.
class DataKeysMissingException implements Exception {
  const new();

  @override
  String toString() => 'DataKeysMissingException';
}

/// Öffnet die verschlüsselten Daten.
class Bootstrap {
  new(this.paths, this.keys, {this.inBackground = true});

  final AppPaths paths;
  final KeyStore keys;

  /// `false` in Tests: Datenbank im selben Isolate.
  final bool inBackground;

  Future<AppEnvironment> open() async {
    final rolledBack = await paths.restoreJournal(keys).recover();
    if (paths.backupTemp.existsSync()) await paths.backupTemp.delete(recursive: true);
    await cleanTemp(paths.temp);
    if (paths.osTemp case final osTemp? when osTemp.path != paths.temp.path) await cleanTemp(osTemp);
    if (paths.database.existsSync()) {
      if (!await keys.hasDataKeys()) throw const DataKeysMissingException();
    } else {
      // Neu installiert (oder neu begonnen): Unter iOS überdauert der Schlüsselbund das Löschen der App. Eine alte
      // Kopplung würde sonst still weiterlaufen und Daten vom anderen Handy zurückholen (Sicherheitsaudit S4).
      // Datenschlüssel und Wiederherstellungscode bleiben – mit ihnen lassen sich alte Sicherungen öffnen.
      await keys.deleteSyncKeys();
    }
    final db = AppDatabase.openEncryptedFile(paths.database, await keys.databaseKey(), inBackground: inBackground);
    try {
      final clock = Hlc(await keys.deviceId());
      final daos = Daos(db, clock);
      // Erste Abfrage öffnet die Datenbank und führt Migrationen aus.
      final latest = await daos.outbox.latestHlc();
      if (latest != null) clock.receive(latest);
      if (await daos.purgeDeleted()) {
        // Freie Seiten mit den entfernten Inhalten verwerfen.
        await db.customStatement('VACUUM');
      }
      await removeOrphanScans(db, paths.scans);
      return AppEnvironment(
        db: db,
        daos: daos,
        files: FileCrypto(await keys.fileKey(), paths.scans),
        keys: keys,
        paths: paths,
        notice: rolledBack ? StartupNotice.restoreRolledBack : StartupNotice.none,
      );
    } on Object {
      await db.close();
      rethrow;
    }
  }
}
