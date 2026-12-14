import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uheft/core/security/key_store.dart';

/// Protokoll des Datenaustauschs beim Wiederherstellen. Bricht die App mitten
/// im Austausch ab (Absturz, Akku leer), rollt der nächste Start alles zurück,
/// was nicht als abgeschlossen markiert ist.
class RestoreJournal {
  new({
    required this.journal,
    required this.database,
    required this.scans,
    required this.old,
    required this.staging,
    required this.keys,
  });

  final File journal;
  final File database;
  final Directory scans;

  /// Bisherige Daten während des Austauschs.
  final Directory old;

  /// Entpackte, geprüfte Sicherung.
  final Directory staging;
  final KeyStore keys;

  static const _swapping = 'swapping';
  static const _committed = 'committed';

  /// Dateien, die zur Datenbank gehören (Sicherung vor Migration, Journal).
  List<File> get _databaseFiles => [
    database,
    File('${database.path}.bak'),
    File('${database.path}-journal'),
    File('${database.path}-wal'),
    File('${database.path}-shm'),
  ];

  Future<void> begin() => _write(_swapping);

  /// Bisherige Daten nach [old], Sicherung aus [staging] an ihren Platz.
  Future<void> swap() async {
    await old.create(recursive: true);
    for (final f in _databaseFiles) {
      if (f.existsSync()) await f.rename(p.join(old.path, p.basename(f.path)));
    }
    if (scans.existsSync()) await scans.rename(p.join(old.path, p.basename(scans.path)));
    await File(p.join(staging.path, 'db', p.basename(database.path))).rename(database.path);
    final stagedScans = Directory(p.join(staging.path, 'scans'));
    if (stagedScans.existsSync()) {
      await stagedScans.rename(scans.path);
    } else {
      await scans.create(recursive: true);
    }
  }

  Future<void> commit() => _write(_committed);

  /// Beim Start: `true`, wenn ein abgebrochener Austausch zurückgerollt wurde.
  Future<bool> recover() async {
    if (!journal.existsSync()) {
      // Reste eines abgebrochenen Entpackens (vor dem Austausch) sind wertlos.
      if (staging.existsSync()) await staging.delete(recursive: true);
      return false;
    }
    final phase = _readPhase();
    if (phase == _committed) {
      await cleanUp();
      return false;
    }
    await rollback();
    return true;
  }

  /// Bisherige Daten und Schlüssel zurück, Sicherung verwerfen.
  Future<void> rollback() async {
    if (old.existsSync()) {
      // Was in [old] liegt, wurde schon verschoben – das Gegenstück am
      // eigentlichen Ort stammt dann aus der Sicherung.
      for (final f in _databaseFiles) {
        final saved = File(p.join(old.path, p.basename(f.path)));
        if (!saved.existsSync()) continue;
        if (f.existsSync()) await f.delete();
        await saved.rename(f.path);
      }
      final savedScans = Directory(p.join(old.path, p.basename(scans.path)));
      if (savedScans.existsSync()) {
        if (scans.existsSync()) await scans.delete(recursive: true);
        await savedScans.rename(scans.path);
      }
    }
    await keys.restorePreviousDataKeys();
    await _deleteWorkFiles();
  }

  /// Nach Erfolg: bisherige Daten und beiseitegelegte Schlüssel löschen.
  Future<void> cleanUp() async {
    await keys.dropPreviousDataKeys();
    await _deleteWorkFiles();
  }

  Future<void> _deleteWorkFiles() async {
    for (final d in [old, staging]) {
      if (d.existsSync()) await d.delete(recursive: true);
    }
    if (journal.existsSync()) await journal.delete();
  }

  String? _readPhase() {
    try {
      final json = jsonDecode(journal.readAsStringSync());
      return json is Map ? json['phase'] as String? : null;
    } on FormatException {
      return null;
    }
  }

  /// Atomar schreiben: erst Temporärdatei, dann umbenennen.
  Future<void> _write(String phase) async {
    final tmp = File('${journal.path}.tmp');
    await tmp.writeAsString(jsonEncode({'phase': phase}), flush: true);
    await tmp.rename(journal.path);
  }
}
