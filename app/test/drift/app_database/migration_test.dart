import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/sync/hlc.dart';

import 'generated/schema.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  // Schema nach jeder Migration wie bei einer Neuinstallation.
  group('Schema-Migrationen', () {
    const versions = GeneratedHelper.versions;
    for (final (i, from) in versions.indexed) {
      for (final to in versions.skip(i + 1)) {
        test('v$from → v$to', () async {
          final schema = await verifier.schemaAt(from);
          final db = AppDatabase(schema.newConnection());
          await verifier.migrateAndValidate(db, to);
          await db.close();
        });
      }
    }
  });

  test('v1 → v2: vorhandene Daten bleiben erhalten, Impfungen sind leer', () async {
    final schema = await verifier.schemaAt(1);
    // Datenbestand wie in Version 0.1.0–0.2.1 (Datumswerte als ISO-Text).
    schema.rawDatabase.execute('''
      INSERT INTO children (id, created_at, updated_at, first_name, last_name, birth_date, sex, color_value)
        VALUES ('c1', '2026-04-01T00:00:00.000Z', 'h1', 'Mia', '', '2026-03-30T00:00:00.000Z', 'f', 4294099504);
      INSERT INTO examinations (id, created_at, updated_at, child_id, exam_id, performed_date, declined, source)
        VALUES ('e1', '2026-07-20T00:00:00.000Z', 'h2', 'c1', 'U4', '2026-07-20T00:00:00.000Z', 0, 'scan');
      INSERT INTO findings (id, created_at, updated_at, examination_id, item_id, value)
        VALUES ('f1', '2026-07-20T00:00:00.000Z', 'h3', 'e1', 'u4.exam.skin.icterus', 'true');
      INSERT INTO measurements (id, created_at, updated_at, child_id, examination_id, date, weight_g, length_mm, head_mm)
        VALUES ('m1', '2026-07-20T00:00:00.000Z', 'h4', 'c1', 'e1', '2026-07-20T00:00:00.000Z', 5890, 600, 410);
      INSERT INTO outbox (entity, entity_id, op, payload, hlc, synced) VALUES ('child', 'c1', 'upsert', '{}', 'h1', 0);
      INSERT INTO settings (key, value) VALUES ('app_lock', '1');
    ''');
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);

    final daos = Daos(db, Hlc('t'));
    final children = await daos.children.watchAll().first;
    expect(children.single.firstName, 'Mia');
    expect(children.single.birthDate, DateTime.utc(2026, 3, 30));
    final exam = await daos.examinations.one('c1', 'U4');
    expect(exam?.performedDate, DateTime.utc(2026, 7, 20));
    expect(await daos.examinations.findingsOf('e1'), {'u4.exam.skin.icterus': true});
    final m = await daos.measurements.forExamination('e1');
    expect((m?.weightG, m?.lengthMm, m?.headMm), (5890, 600, 410));
    expect(await daos.settings.read('app_lock'), '1');
    expect(await daos.outbox.pendingCount(), 1);
    expect(await db.select(db.vaccinations).get(), isEmpty);
    await db.close();
  });

  test('v2 → v3: Impfungen bleiben erhalten, Impftermine sind leer', () async {
    final schema = await verifier.schemaAt(2);
    schema.rawDatabase.execute('''
      INSERT INTO children (id, created_at, updated_at, first_name, last_name, birth_date, sex, color_value)
        VALUES ('c1', '2026-04-01T00:00:00.000Z', 'h1', 'Mia', '', '2026-03-30T00:00:00.000Z', 'f', 4294099504);
      INSERT INTO vaccinations (id, created_at, updated_at, child_id, date, antigens, source)
        VALUES ('v1', '2026-06-04T00:00:00.000Z', 'h2', 'c1', '2026-06-04T00:00:00.000Z', '["measles","mumps","rubella"]', 'manual');
    ''');
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 3);

    final antigens = await db.customSelect('SELECT antigens FROM vaccinations').get();
    expect(antigens.single.read<String>('antigens'), '["measles","mumps","rubella"]');
    expect(await db.customSelect('SELECT * FROM vaccination_appointments').get(), isEmpty);
    await db.close();
  });

  test('v3 → v4: Standard-Impfstoffe bekommen ihre ID, frei kombinierte Einträge werden gelöscht', () async {
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase.execute('''
      INSERT INTO children (id, created_at, updated_at, first_name, last_name, birth_date, sex, color_value)
        VALUES ('c1', '2026-04-01T00:00:00.000Z', 'h1', 'Mia', '', '2026-03-30T00:00:00.000Z', 'f', 4294099504);
      INSERT INTO vaccinations (id, created_at, updated_at, child_id, date, antigens, batch_number, source) VALUES
        ('six', '2026-06-04T00:00:00.000Z', 'h2', 'c1', '2026-06-04T00:00:00.000Z',
          '["diphtheria","hepb","hib","pertussis","polio","tetanus"]', 'AB12', 'manual'),
        ('mmr', '2026-06-04T00:00:00.000Z', 'h3', 'c1', '2026-06-04T00:00:00.000Z',
          '["measles","mumps","rubella"]', NULL, 'manual'),
        ('mix', '2026-06-04T00:00:00.000Z', 'h4', 'c1', '2026-06-04T00:00:00.000Z',
          '["hepb","pneumo"]', NULL, 'manual');
      INSERT INTO outbox (entity, entity_id, op, payload, hlc, synced) VALUES
        ('vaccination', 'six', 'upsert', '{"id":"six","antigens":"[]"}', 'h2', 0),
        ('vaccination', 'mix', 'upsert', '{"id":"mix","antigens":"[]"}', 'h4', 0);
    ''');
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 4);

    final daos = Daos(db, Hlc('t'));
    final rows = await daos.vaccinations.watchForChild('c1').first;
    expect({for (final v in rows) v.id: v.vaccine}, {'six': 'six_in_one', 'mmr': 'mmr'});
    expect(rows.firstWhere((v) => v.id == 'six').batchNumber, 'AB12');
    final outbox = {for (final e in await daos.outbox.pending()) e.entityId: e};
    expect(outbox['mix']!.op, 'delete');
    expect(jsonDecode(outbox['mix']!.payload), {'id': 'mix'});
    expect(jsonDecode(outbox['six']!.payload), {'id': 'six', 'vaccine': 'six_in_one'});
    await db.close();
  });
}
