import 'dart:io';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/features/children/application/remove_child.dart';

/// Gelöscht heißt gelöscht: keine Reste in Tabellen, Outbox, Dateien – auch nicht
/// aus Versionen, die nur per Tombstone gelöscht haben.
void main() {
  /// Ein Kind mit einem Eintrag in jeder Tabelle; liefert die ID.
  Future<String> fullChild(Daos daos, String name, {String scan = 'scan.uhf'}) async {
    final child = await daos.children.create(firstName: name, birthDate: DateTime.utc(2026));
    final exam = await daos.examinations.ensure(child.id, 'U4');
    await daos.examinations.save(exam.copyWith(remarks: Value('Befund $name')));
    await daos.examinations.setFinding(exam.id, 'u4.exam.skin.icterus', true);
    await daos.measurements.save(childId: child.id, examinationId: exam.id, date: DateTime.utc(2026, 4), weightG: 6000);
    await daos.attachments.add(childId: child.id, examinationId: exam.id, fileName: scan, sha256: 'x', ocrText: name);
    await daos.notes.add(child.id, 'Notiz $name');
    await daos.stool.add(child.id, DateTime.utc(2026, 1, 5), 3);
    await daos.teeth.setErupted(child.id, 51, DateTime.utc(2026, 9));
    await daos.vaccinations.save(childId: child.id, date: DateTime.utc(2026, 3), vaccine: 'mmr');
    await daos.settings.write('vaccinations_skipped_${child.id}', '["mmr"]');
    await daos.vaccinationAppointments.save(
      childId: child.id,
      date: DateTime.utc(2026, 11),
      doses: {const DoseKey('mmr', 1)},
      note: 'Termin $name',
    );
    return child.id;
  }

  Future<String> everything(AppDatabase db) async {
    final buffer = StringBuffer();
    for (final table in db.allTables) {
      for (final row in await db.customSelect('SELECT * FROM ${table.actualTableName}').get()) {
        buffer.writeln(row.data.values.join('|'));
      }
    }
    return buffer.toString();
  }

  group('in der Datenbank', () {
    late AppDatabase db;
    late Daos daos;

    setUp(() {
      db = AppDatabase.memory();
      daos = Daos(db, Hlc('test'));
    });
    tearDown(() => db.close());

    List<TableInfo<Table, Object?>> syncTables() => [
      for (final t in db.allTables)
        if (t is SyncColumns) t,
    ];

    Future<int> count(TableInfo<Table, Object?> table, [String where = '1']) async {
      final row = await db.customSelect('SELECT COUNT(*) AS c FROM ${table.actualTableName} WHERE $where').getSingle();
      return row.read<int>('c');
    }

    test('fullChild füllt jede Tabelle – neue Tabellen fallen in den Löschtests auf', () async {
      await fullChild(daos, 'Mia');
      for (final table in syncTables()) {
        expect(await count(table), greaterThan(0), reason: '${table.actualTableName} in fullChild ergänzen');
      }
    });

    test('Kind entfernen leert jede Tabelle, die auf das Kind verweist', () async {
      final mia = await fullChild(daos, 'Mia');
      final withChild = syncTables().where((t) => t.columnsByName.containsKey('child_id')).toList();
      expect(withChild, isNotEmpty);
      await daos.children.remove(mia);
      for (final table in withChild) {
        expect(await count(table, "child_id = '$mia'"), 0, reason: table.actualTableName);
      }
    });

    test('Aufräumen entfernt Tombstones aus jeder Tabelle', () async {
      await fullChild(daos, 'Mia');
      // Das Kind selbst räumt `remove` weg, Untersuchungen wurden nie einzeln per Tombstone gelöscht.
      final tables = syncTables().where((t) => t != db.children && t != db.examinations).toList();
      for (final table in tables) {
        await db.customStatement('UPDATE ${table.actualTableName} SET deleted_at = 1');
      }
      expect(await daos.purgeDeleted(), isTrue);
      for (final table in tables) {
        expect(await count(table), 0, reason: '${table.actualTableName} fehlt in Daos.purgeDeleted');
      }
    });

    test('Kind entfernen löscht alle Einträge, Outbox ohne Inhalte', () async {
      final mia = await fullChild(daos, 'Mia', scan: 'mia.uhf');
      await fullChild(daos, 'Ben', scan: 'ben.uhf');

      expect(await daos.children.remove(mia), ['mia.uhf']);

      final rest = await everything(db);
      expect(rest, isNot(contains('Mia')));
      expect(rest, isNot(contains('mia.uhf')));
      expect(rest, contains('Notiz Ben'), reason: 'das andere Kind bleibt unberührt');
      expect(await daos.settings.read('vaccinations_skipped_$mia'), isNull, reason: 'Einstellungen je Kind gehen mit');
      final deletes = await (db.select(db.outbox)..where((o) => o.op.equals('delete'))).get();
      expect(
        deletes,
        hasLength(10),
        reason: 'Kind, Untersuchung, Befund, Maß, Scan, Notiz, Stuhl, Zahn, Impfung, Impftermin',
      );
    });

    test('Altdaten mit Tombstones werden beim Aufräumen entfernt', () async {
      final mia = await fullChild(daos, 'Mia');
      final ben = await fullChild(daos, 'Ben', scan: 'ben.uhf');
      final note = await daos.notes.add(ben, 'Gelöschte Notiz');
      // So hat Version 0.5.0 gelöscht: nur `deleted_at` gesetzt, Outbox mit jedem Stand.
      final gone = DateTime.utc(2026, 5);
      await (db.update(db.children)..where((c) => c.id.equals(mia))).write(ChildrenCompanion(deletedAt: Value(gone)));
      await (db.update(db.notes)..where((n) => n.id.equals(note.id))).write(NotesCompanion(deletedAt: Value(gone)));
      await db
          .into(db.outbox)
          .insert(
            OutboxCompanion.insert(
              entity: 'note',
              entityId: note.id,
              op: 'upsert',
              payload: '{"body":"Alte Fassung"}',
              hlc: '0',
            ),
          );

      expect(await daos.purgeDeleted(), isTrue);

      final rest = await everything(db);
      expect(rest, isNot(contains('Mia')));
      expect(rest, isNot(contains('Gelöschte Notiz')));
      expect(rest, isNot(contains('Alte Fassung')));
      expect(rest, contains('Notiz Ben'));
      final outbox = await db.select(db.outbox).get();
      expect(
        outbox.map((e) => (e.entity, e.entityId)).toSet(),
        hasLength(outbox.length),
        reason: 'je Datensatz einmal',
      );
      expect(await daos.purgeDeleted(), isFalse, reason: 'beim nächsten Start nichts mehr zu tun');
    });
  });

  group('auf dem Gerät', () {
    late Directory dir;
    late AppPaths paths;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      dir = Directory.systemTemp.createTempSync('uheft_delete');
      paths = AppPaths(Directory('${dir.path}/support')..createSync(), Directory('${dir.path}/tmp')..createSync());
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('Kind entfernen löscht auch die Scan-Dateien; verwaiste Scans räumt der Start weg', () async {
      var env = await Bootstrap(paths, KeyStore(), inBackground: false).open();
      final mia = await env.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
      final stored = await env.files.store(Uint8List.fromList([1, 2, 3]), 'seite.uhf');
      await env.daos.attachments.add(childId: mia.id, fileName: stored.fileName, sha256: stored.sha256);
      final orphan = File('${paths.scans.path}/verwaist.uhf')..writeAsBytesSync([0]);

      await RemoveChild(env.daos, env.files).call(mia.id);
      expect(File('${paths.scans.path}/seite.uhf').existsSync(), isFalse);
      expect(orphan.existsSync(), isTrue);
      await env.dispose();

      env = await Bootstrap(paths, KeyStore(), inBackground: false).open();
      expect(orphan.existsSync(), isFalse);
      await env.dispose();
    });

    test('gelöschte Inhalte werden überschrieben (secure_delete)', () async {
      final env = await Bootstrap(paths, KeyStore(), inBackground: false).open();
      final row = await env.db.customSelect('PRAGMA secure_delete').getSingle();
      expect(row.data.values.single, 1);
      await env.dispose();
    });

    test('iOS: Zwischenbilder in tmp/ werden ebenfalls aufgeräumt', () async {
      final osTemp = Directory('${dir.path}/ostmp')..createSync();
      final old = File('${osTemp.path}/scan-alt.jpg')
        ..writeAsStringSync('x')
        ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 2)));
      final ios = AppPaths(paths.support, paths.temp, osTemp: osTemp);
      final env = await Bootstrap(ios, KeyStore(), inBackground: false).open();
      expect(old.existsSync(), isFalse);
      await env.dispose();
    });
  });
}
