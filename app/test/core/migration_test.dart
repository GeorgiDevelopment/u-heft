import 'dart:io';

import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uheft/core/db/database.dart';

/// Schema, wie es Version 0.1.0–0.2.1 auf den Geräten angelegt hat.
final _shippedV1 = File('test/fixtures/schema_v1.sql').readAsStringSync();

void main() {
  test('ausgeliefertes Schema v1 migriert auf das aktuelle Modell', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute(_shippedV1)
          ..userVersion = 1,
      ),
    );
    await db.validateDatabaseSchema();
    await db.close();
  });

  group('Sicherung vor Migration', () {
    late Directory dir;
    late File file;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('uheft_mig');
      file = File('${dir.path}/uheft.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    Database open(int version) => sqlite3.open(file.path)..userVersion = version;

    test('älteres Schema → Sicherung anlegen', () {
      final raw = open(1);
      backupBeforeMigration(raw, file, 2);
      raw.close();
      expect(File('${file.path}.bak').existsSync(), isTrue);
    });

    test('aktuelles Schema → alte Sicherung entfernen', () {
      File('${file.path}.bak').writeAsStringSync('alt');
      final raw = open(2);
      backupBeforeMigration(raw, file, 2);
      raw.close();
      expect(File('${file.path}.bak').existsSync(), isFalse);
    });

    test('neue Datenbank (Version 0) → keine Sicherung', () {
      final raw = open(0);
      backupBeforeMigration(raw, file, 2);
      raw.close();
      expect(File('${file.path}.bak').existsSync(), isFalse);
    });
  });
}
