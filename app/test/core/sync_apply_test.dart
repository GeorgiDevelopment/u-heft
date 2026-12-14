import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/core/sync/hlc.dart';

/// Ein Gerät mit eigener Datenbank und Uhr – die Zeit stellt der Test.
class _Device {
  new(String id) : db = AppDatabase.memory() {
    daos = Daos(db, Hlc(id, now: () => time));
  }

  final AppDatabase db;
  late final Daos daos;
  static int time = 1_000_000;

  /// Schickt alle offenen Änderungen an [other] (wie Push + Pull über den Server).
  Future<SyncApplyResult> sendTo(_Device other) async {
    final pending = await daos.outbox.pending();
    final result = await other.daos.sync.apply([for (final e in pending) SyncChange.fromEntry(e)]);
    for (final e in pending) {
      await daos.outbox.markSynced(e.entity, e.entityId, e.hlc);
    }
    return result;
  }

  Future<void> syncWith(_Device other) async {
    await sendTo(other);
    await other.sendTo(this);
    await sendTo(other);
  }
}

void tick([int ms = 1000]) => _Device.time += ms;

void main() {
  late _Device a;
  late _Device b;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    a = _Device('aaaa');
    b = _Device('bbbb');
  });

  tearDown(() async {
    await a.db.close();
    await b.db.close();
  });

  Future<Child> sharedChild() async {
    final child = await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    await a.syncWith(b);
    return child;
  }

  test('jede synchronisierbare Tabelle ist im Abgleich eingetragen', () {
    final schema = {
      for (final table in a.db.allTables)
        if (table is SyncColumns) table.actualTableName,
    };
    expect(schema, isNotEmpty);
    expect(a.daos.sync.syncedTables, schema);
  });

  test('neue Datensätze kommen vollständig an, Echo ändert nichts', () async {
    final child = await sharedChild();
    final exam = await a.daos.examinations.ensure(child.id, 'U2');
    await a.daos.examinations.setFinding(exam.id, 'u2.exam.skin.icterus', true);
    await a.daos.notes.add(child.id, 'Fragen zur Ernährung');

    final result = await a.sendTo(b);
    expect(result.applied, 3);
    expect((await b.daos.children.byId(child.id))?.firstName, 'Mia');
    expect(await b.daos.examinations.findingsOf(exam.id), {'u2.exam.skin.icterus': true});
    // Was übernommen wurde, geht nicht zurück.
    expect(await b.daos.outbox.pendingCount(), 0);
    // Dieselben Änderungen noch einmal: nichts passiert.
    final again = await b.daos.sync.apply([
      for (final e in await a.db.select(a.db.outbox).get()) SyncChange.fromEntry(e),
    ]);
    expect(again.applied, 0);
  });

  test('gleichzeitige Änderungen verschiedener Felder bleiben beide erhalten', () async {
    final child = await sharedChild();
    tick();
    await a.daos.children.save((await a.daos.children.byId(child.id))!.copyWith(firstName: 'Mia Sophie'));
    tick();
    await b.daos.children.save((await b.daos.children.byId(child.id))!.copyWith(lastName: 'Muster'));

    await a.syncWith(b);

    for (final device in [a, b]) {
      final merged = (await device.daos.children.byId(child.id))!;
      expect((merged.firstName, merged.lastName), ('Mia Sophie', 'Muster'));
    }
    expect(await a.daos.outbox.pendingCount(), 0);
    expect(await b.daos.outbox.pendingCount(), 0);
  });

  test('dasselbe Feld: die spätere Änderung gewinnt auf beiden Geräten', () async {
    final child = await sharedChild();
    tick();
    await b.daos.children.save((await b.daos.children.byId(child.id))!.copyWith(firstName: 'Mila'));
    tick();
    await a.daos.children.save((await a.daos.children.byId(child.id))!.copyWith(firstName: 'Mina'));

    await b.syncWith(a);

    expect((await a.daos.children.byId(child.id))!.firstName, 'Mina');
    expect((await b.daos.children.byId(child.id))!.firstName, 'Mina');
  });

  test('Löschen gewinnt gegen spätere Änderung und nimmt Abhängiges mit', () async {
    final child = await sharedChild();
    final note = await b.daos.notes.add(child.id, 'Notiz');
    await a.daos.attachments.add(childId: child.id, fileName: 'scan.uhf', sha256: 'abc');
    await a.syncWith(b);

    tick();
    await a.daos.children.remove(child.id);
    tick();
    await b.daos.notes.save(note.copyWith(body: 'Notiz geändert'));
    final result = await a.sendTo(b);
    await b.sendTo(a);

    expect(result.scansToDelete, ['scan.uhf']);
    for (final device in [a, b]) {
      expect(await device.daos.children.byId(child.id), isNull);
      expect(await device.db.select(device.db.notes).get(), isEmpty);
    }
  });

  test('Änderung für ein gelöschtes Kind wird verworfen', () async {
    final child = await sharedChild();
    await a.daos.children.remove(child.id);
    await b.daos.notes.add(child.id, 'offline geschrieben');

    await b.sendTo(a);

    expect(await a.db.select(a.db.notes).get(), isEmpty);
  });

  test('beide legen dieselbe Untersuchung und denselben Befund an – kein Duplikat', () async {
    final child = await sharedChild();
    final examA = await a.daos.examinations.ensure(child.id, 'U3');
    final examB = await b.daos.examinations.ensure(child.id, 'U3');
    expect(examA.id, examB.id);
    tick();
    await a.daos.examinations.setFinding(examA.id, 'u3.item', 'links');
    tick();
    await b.daos.examinations.setFinding(examB.id, 'u3.item', 'rechts');

    await a.syncWith(b);

    for (final device in [a, b]) {
      expect(await device.db.select(device.db.examinations).get(), hasLength(1));
      expect(await device.daos.examinations.findingsOf(examA.id), {'u3.item': 'rechts'});
    }
  });

  test('ein entfernter und neu gesetzter Befund kommt wieder (natürliche ID)', () async {
    final child = await sharedChild();
    final exam = await a.daos.examinations.ensure(child.id, 'U4');
    await a.daos.examinations.setFinding(exam.id, 'u4.item', true);
    await a.syncWith(b);
    tick();
    await a.daos.examinations.setFinding(exam.id, 'u4.item', null);
    await a.syncWith(b);
    expect(await b.daos.examinations.findingsOf(exam.id), isEmpty);
    tick();
    await b.daos.examinations.setFinding(exam.id, 'u4.item', true);
    await b.syncWith(a);

    expect(await a.daos.examinations.findingsOf(exam.id), {'u4.item': true});
  });

  test('Befund unter alter Zufalls-ID: der neuere Stand bleibt, der andere wird gelöscht', () async {
    final child = await sharedChild();
    final exam = await a.daos.examinations.ensure(child.id, 'U5');
    await a.syncWith(b);
    // Altbestand: derselbe Befund mit zufälliger ID auf Gerät B.
    tick();
    final hlc = b.daos.children.clock.next();
    await b.daos.examinations.upsert(
      b.db.findings,
      'finding',
      'legacy-id',
      FindingsCompanion.insert(
        id: 'legacy-id',
        createdAt: DateTime.utc(2026),
        updatedAt: hlc,
        examinationId: exam.id,
        itemId: 'u5.item',
        value: jsonEncode('alt'),
      ),
      hlc,
    );
    tick();
    await a.daos.examinations.setFinding(exam.id, 'u5.item', 'neu');

    await a.syncWith(b);

    for (final device in [a, b]) {
      final rows = await device.db.select(device.db.findings).get();
      expect(rows.map((f) => f.value), [jsonEncode('neu')]);
    }
  });

  test('Einstellungen je Kind werden synchronisiert, Geräteeinstellungen nicht', () async {
    final child = await sharedChild();
    await a.daos.settings.write('vaccinations_skipped_${child.id}', '["rota"]');
    await a.daos.settings.write('app_lock', '1');

    await a.sendTo(b);

    expect(await b.daos.settings.read('vaccinations_skipped_${child.id}'), '["rota"]');
    expect(await b.daos.settings.read('app_lock'), isNull);
    tick();
    await b.daos.settings.remove('vaccinations_skipped_${child.id}');
    await b.sendTo(a);
    expect(await a.daos.settings.read('vaccinations_skipped_${child.id}'), isNull);
  });

  test('Gegenseite kann geräteeigene Einstellungen nicht löschen', () async {
    final child = await sharedChild();
    await b.daos.settings.write('app_lock', '1');
    await b.daos.settings.write('backup_without_code', '1');
    final hlc = Hlc('evil', now: () => _Device.time + 1_000_000).next();

    // Direkt gelöscht, über die LIKE-Platzhalter `_`/`%` oder als „Kind“ mit passender ID.
    await b.daos.sync.apply([
      SyncChange(entity: 'setting', id: 'app_lock', op: 'delete', hlc: hlc),
      SyncChange(entity: 'child', id: 'pp_lock', op: 'delete', hlc: hlc),
      SyncChange(entity: 'child', id: '%', op: 'delete', hlc: hlc),
    ]);

    expect(await b.daos.settings.read('app_lock'), '1');
    expect(await b.daos.settings.read('backup_without_code'), '1');
    expect(await b.daos.children.byId(child.id), isNotNull);
  });

  test('Scan-Dateinamen mit Pfad werden aus dem Sync nicht übernommen', () async {
    final child = await sharedChild();
    final hlc = Hlc('evil', now: () => _Device.time + 1_000_000).next();
    final scan = await a.daos.attachments.add(childId: child.id, fileName: 'scan.uhf', sha256: 'x');
    final row = {...scan.toJson(), 'fileName': '../uheft.sqlite'};

    final result = await b.daos.sync.apply([
      SyncChange(entity: 'attachment', id: scan.id, op: 'upsert', hlc: hlc, row: row),
      SyncChange(entity: 'attachment', id: scan.id, op: 'delete', hlc: hlc),
    ]);

    expect(await b.db.select(b.db.attachments).get(), isEmpty);
    expect(result.scansToDelete, isEmpty);
  });

  test('Backfill trägt Datensätze ohne Outbox-Eintrag nach', () async {
    final child = await a.daos.children.create(firstName: 'Ida', birthDate: DateTime.utc(2025));
    await a.db.delete(a.db.outbox).go();

    expect(await a.daos.sync.backfill(), 1);
    expect(await a.daos.sync.backfill(), 0);
    await a.sendTo(b);
    expect((await b.daos.children.byId(child.id))?.firstName, 'Ida');
  });

  test('unveränderte Felder behalten ihren Zeitstempel', () async {
    final child = await a.daos.children.create(firstName: 'Ole', birthDate: DateTime.utc(2025));
    final created = (await a.db.select(a.db.outbox).getSingle()).hlc;
    tick();
    await a.daos.children.save(child.copyWith(lastName: 'Muster'));

    final entry = await a.db.select(a.db.outbox).getSingle();
    final clocks = (jsonDecode(entry.fieldHlc!) as Map<String, dynamic>).cast<String, String>();
    expect(clocks['firstName'], created);
    expect(clocks.containsKey('lastName'), isFalse);
    expect(entry.hlc, isNot(created));
  });

  test('übernommene Uhrzeit: lokale Änderungen danach sind jünger', () async {
    final child = await sharedChild();
    // B geht eine Stunde vor.
    tick(3_600_000);
    await b.daos.children.save((await b.daos.children.byId(child.id))!.copyWith(firstName: 'B'));
    _Device.time -= 3_600_000;
    await b.sendTo(a);
    await a.daos.children.save((await a.daos.children.byId(child.id))!.copyWith(firstName: 'A'));
    await a.sendTo(b);

    expect((await b.daos.children.byId(child.id))!.firstName, 'A');
  });

  test('Datensatz bleibt nach Merge-Konflikt beim Server offen', () async {
    final child = await sharedChild();
    tick();
    await a.daos.children.save((await a.daos.children.byId(child.id))!.copyWith(firstName: 'X'));
    tick();
    await b.daos.children.save((await b.daos.children.byId(child.id))!.copyWith(lastName: 'Y'));
    // B empfängt A's Stand, eigenes Feld gewinnt → neuer Stand muss raus.
    await a.sendTo(b);
    expect(await b.daos.outbox.pendingCount(), 1);
    final pending = (await b.daos.outbox.pending()).single;
    expect(jsonDecode(pending.payload), containsPair('firstName', 'X'));
    expect(jsonDecode(pending.payload), containsPair('lastName', 'Y'));
    expect(await b.db.select(b.db.children).getSingle(), isA<Child>().having((c) => c.updatedAt, 'hlc', pending.hlc));
  });
}
