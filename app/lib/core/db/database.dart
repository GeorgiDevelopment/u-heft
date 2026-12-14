import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:meta/meta.dart';
import 'package:sqlite3/sqlite3.dart' show Database, sqlite3;
import 'package:uheft/core/db/database.steps.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Children,
    Examinations,
    Findings,
    Measurements,
    Attachments,
    Notes,
    StoolObservations,
    Teeth,
    Vaccinations,
    VaccinationAppointments,
    Outbox,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  /// In-Memory-Datenbank für Tests.
  factory memory() => AppDatabase(NativeDatabase.memory());

  /// Bei jeder Schemaänderung erhöhen und `dart run drift_dev make-migrations`
  /// ausführen.
  static const currentSchemaVersion = 5;

  @override
  int get schemaVersion => currentSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Indizes stehen als @TableIndex an den Tabellen (gleiche Namen wie in v1).
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // v2: Impfungen
      from1To2: (m, schema) async {
        await m.createTable(schema.vaccinations);
        await m.createIndex(schema.idxVaccChild);
      },
      // v3: Impftermine
      from2To3: (m, schema) async {
        await m.createTable(schema.vaccinationAppointments);
        await m.createIndex(schema.idxVaccApptChild);
      },
      // v4: Impfungen nur noch als Standard-Impfstoff (Spalte `vaccine` statt freier Antigen-Liste).
      from3To4: (m, schema) => _vaccinesFromAntigens(m, schema.vaccinations),
      // v5: Familien-Sync – Zeitstempel je Feld in der Outbox, Suche nach Datensatz.
      from4To5: (m, schema) async {
        await m.addColumn(schema.outbox, schema.outbox.fieldHlc);
        await m.createIndex(schema.idxOutboxEntity);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// v3 → v4: Jede Impfung bekommt die ID ihres Standard-Impfstoffs. Frei kombinierte Einträge (bis 0.7.0 nur
  /// bei Testern) passen zu keinem Impfstoff und werden endgültig gelöscht – in der Outbox bleibt nur ein
  /// Löschvermerk, gespeicherte Stände enthalten danach den Impfstoff statt der Antigene.
  static Future<void> _vaccinesFromAntigens(Migrator m, TableInfo<Table, dynamic> vaccinations) async {
    String quote(String s) => "'${s.replaceAll("'", "''")}'";
    // Gespeichert wurde die sortierte JSON-Liste der Antigen-IDs.
    final byAntigens = {for (final v in Vaccines.all) quote(jsonEncode(v.antigenIds.toList()..sort())): quote(v.id)};
    final known = byAntigens.keys.join(', ');
    final db = m.database;
    await db.customStatement(
      "UPDATE outbox SET op = 'delete', payload = json_object('id', entity_id) "
      "WHERE entity = 'vaccination' AND entity_id IN (SELECT id FROM vaccinations WHERE antigens NOT IN ($known))",
    );
    await db.customStatement('DELETE FROM vaccinations WHERE antigens NOT IN ($known)');
    final vaccine = vaccinations.columnsByName['vaccine']!;
    await m.alterTable(
      TableMigration(
        vaccinations,
        newColumns: [vaccine],
        columnTransformer: {
          vaccine: CustomExpression<String>(
            'CASE antigens ${[for (final e in byAntigens.entries) 'WHEN ${e.key} THEN ${e.value}'].join(' ')} END',
          ),
        },
      ),
    );
    await db.customStatement(
      r"UPDATE outbox SET payload = json_set(json_remove(payload, '$.antigens'), '$.vaccine', "
      '(SELECT vaccine FROM vaccinations v WHERE v.id = outbox.entity_id)) '
      "WHERE entity = 'vaccination' AND op = 'upsert' AND entity_id IN (SELECT id FROM vaccinations)",
    );
  }

  /// Öffnet die verschlüsselte Datenbank (Pfad aus `AppPaths.database`).
  static AppDatabase openEncryptedFile(File file, String passphrase, {bool inBackground = true}) {
    void setup(Database db) {
      _applyKey(db, passphrase);
      backupBeforeMigration(db, file, currentSchemaVersion);
    }

    return AppDatabase(
      inBackground ? NativeDatabase.createInBackground(file, setup: setup) : NativeDatabase(file, setup: setup),
    );
  }

  /// Konsistente Kopie für die Sicherung – verschlüsselt mit demselben
  /// Schlüssel (SQLite3MultipleCiphers übernimmt ihn bei `VACUUM INTO`, siehe
  /// [verifyEncryptedFile]). Liefert die Scan-Dateien, die zu diesem Stand gehören.
  Future<List<String>> snapshotTo(File target) => exclusively(() async {
    final rows = await customSelect('SELECT file_name FROM attachments WHERE deleted_at IS NULL').get();
    if (target.existsSync()) target.deleteSync();
    await customStatement('VACUUM INTO ?', [target.path]);
    return [for (final r in rows) r.read<String>('file_name')];
  });

  /// Prüft eine Datenbankdatei außerhalb von Drift (synchron – Aufrufer nutzen
  /// `Isolate.run`): verschlüsselt, Schlüssel passt, unbeschädigt. Ist die
  /// Datei unverschlüsselt, wird sie verschlüsselt. Liefert `user_version`.
  static int verifyEncryptedFile(String path, String passphrase) {
    if (_isPlaintext(path)) {
      final plain = sqlite3.open(path);
      try {
        plain.execute("PRAGMA rekey = '${_escape(passphrase)}'");
      } finally {
        plain.close();
      }
      if (_isPlaintext(path)) throw StateError('Kopie der Datenbank ist unverschlüsselt.');
    }
    final db = sqlite3.open(path);
    try {
      _applyKey(db, passphrase);
      final check = db.select('PRAGMA quick_check').first.values.first;
      if (check != 'ok') throw StateError('Datenbank beschädigt: $check');
      return db.userVersion;
    } finally {
      db.close();
    }
  }

  /// Entfernt Einstellungen direkt in einer (geschlossenen) Datenbankdatei – einzelne [keys] und alle, die mit
  /// einem der [prefixes] beginnen.
  static void deleteSettingsInFile(
    String path,
    String passphrase,
    Iterable<String> keys, {
    Iterable<String> prefixes = const [],
  }) {
    final db = sqlite3.open(path);
    try {
      _applyKey(db, passphrase);
      final statement = db.prepare('DELETE FROM settings WHERE key = ?');
      try {
        for (final key in keys) {
          statement.execute([key]);
        }
      } finally {
        statement.close();
      }
      for (final prefix in prefixes) {
        db.execute('DELETE FROM settings WHERE substr(key, 1, ?) = ?', [prefix.length, prefix]);
      }
    } finally {
      db.close();
    }
  }

  static void _applyKey(Database db, String passphrase) {
    // Schlüssel setzen, bevor irgendetwas gelesen wird.
    db.execute("PRAGMA key = '${_escape(passphrase)}'");
    // Schlägt fehl, wenn der Schlüssel falsch ist oder keine
    // Verschlüsselung verfügbar ist – lieber laut als unverschlüsselt.
    if (db.select('PRAGMA cipher').isEmpty) {
      throw StateError('SQLite ohne Verschlüsselung gebaut – Abbruch.');
    }
    db
      ..select('SELECT count(*) FROM sqlite_master')
      // Eine eingespielte Sicherung bringt ihr Schema mit: Funktionen mit Nebenwirkungen
      // dürfen in Triggern und Views nicht laufen.
      ..execute('PRAGMA trusted_schema = OFF')
      // Gelöschte Inhalte überschreiben statt nur freizugeben – auch nach dem
      // Entschlüsseln bleiben keine Reste in den Seiten.
      ..execute('PRAGMA secure_delete = ON');
  }

  static String _escape(String passphrase) => passphrase.replaceAll("'", "''");

  static bool _isPlaintext(String path) {
    final raf = File(path).openSync();
    try {
      return String.fromCharCodes(raf.readSync(16)).startsWith('SQLite format 3');
    } finally {
      raf.closeSync();
    }
  }
}

/// Sichert die (verschlüsselte) Datenbankdatei, bevor eine Migration läuft:
/// `uheft.sqlite` → `uheft.sqlite.bak`. Läuft im Setup, also bevor Drift
/// etwas schreibt. Ist die Datenbank schon auf dem aktuellen Stand (nächster
/// Start nach erfolgreicher Migration), wird die Sicherung wieder gelöscht.
@visibleForTesting
void backupBeforeMigration(Database db, File file, int targetVersion) {
  final backup = File('${file.path}.bak');
  final version = db.userVersion;
  if (version > 0 && version < targetVersion) {
    file.copySync(backup.path);
  } else if (version == targetVersion && backup.existsSync()) {
    backup.deleteSync();
  }
}
