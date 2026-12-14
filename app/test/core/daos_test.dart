import 'dart:convert';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/sync/hlc.dart';

void main() {
  late AppDatabase db;
  late Daos daos;

  setUp(() {
    db = AppDatabase.memory();
    daos = Daos(db, Hlc('test'));
  });

  tearDown(() => db.close());

  test('jede Änderung landet in der Outbox', () async {
    final child = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    final exam = await daos.examinations.ensure(child.id, 'U2');
    await daos.examinations.save(exam.copyWith(practiceName: const Value('Praxis Sonnenschein')));
    await daos.examinations.setFinding(exam.id, 'u2.exam.skin.icterus', true);

    final log = await db.select(db.outbox).get();
    // Je Datensatz der letzte Stand: Die Untersuchung steht einmal drin, mit Praxis.
    expect(log.map((e) => e.entity), ['child', 'examination', 'finding']);
    expect((jsonDecode(log[1].payload) as Map<String, dynamic>)['practiceName'], 'Praxis Sonnenschein');
    // HLC-Zeitstempel sind streng monoton.
    final hlcs = log.map((e) => e.hlc).toList();
    expect(List.of(hlcs)..sort(), hlcs);
    expect(hlcs.toSet().length, hlcs.length);
    expect(await daos.outbox.pendingCount(), 3);
  });

  test('ensure legt jede Untersuchung nur einmal an', () async {
    final child = await daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2026));
    final a = await daos.examinations.ensure(child.id, 'U3');
    final b = await daos.examinations.ensure(child.id, 'U3');
    expect(a.id, b.id);
  });

  test('Befunde setzen und wieder entfernen (endgültig)', () async {
    final child = await daos.children.create(firstName: 'Ida', birthDate: DateTime.utc(2026));
    final exam = await daos.examinations.ensure(child.id, 'U4');
    await daos.examinations.setFinding(exam.id, 'x.flag', true);
    await daos.examinations.setFinding(exam.id, 'x.text', 'Hinweis');
    expect(await daos.examinations.findingsOf(exam.id), {'x.flag': true, 'x.text': 'Hinweis'});

    await daos.examinations.setFinding(exam.id, 'x.flag', false);
    expect(await daos.examinations.findingsOf(exam.id), {'x.text': 'Hinweis'});
    final raw = await db.select(db.findings).get();
    expect(raw.map((f) => f.itemId), ['x.text'], reason: 'gelöschte Werte bleiben nicht erhalten');

    await daos.examinations.setFinding(exam.id, 'x.flag', true);
    expect((await daos.examinations.findingsOf(exam.id))['x.flag'], true);
  });

  test('Felder lassen sich wieder leeren', () async {
    final child = await daos.children.create(firstName: 'Kai', birthDate: DateTime.utc(2026));
    final exam = await daos.examinations.ensure(child.id, 'U5');
    final withPractice = await daos.examinations.save(exam.copyWith(practiceName: const Value('Praxis')));
    final cleared = await daos.examinations.save(withPractice.copyWith(practiceName: const Value(null)));
    expect(cleared.practiceName, isNull);
  });

  test('gelöschte Kinder verschwinden aus der Liste', () async {
    final child = await daos.children.create(firstName: 'Tom', birthDate: DateTime.utc(2026));
    expect((await daos.children.watchAll().first).length, 1);
    await daos.children.remove(child.id);
    expect(await daos.children.watchAll().first, isEmpty);
  });

  test('Stuhlfarbe nur 1–7', () async {
    final child = await daos.children.create(firstName: 'Lea', birthDate: DateTime.utc(2026));
    expect(() => daos.stool.add(child.id, DateTime.utc(2026, 1, 5), 8), throwsRangeError);
  });

  test('Stuhlfarbe: am selben Tag der neueste Eintrag zuerst', () async {
    final child = await daos.children.create(firstName: 'Lea', birthDate: DateTime.utc(2026));
    for (final field in [3, 6, 2]) {
      // UUIDv7 ist millisekundengenau – echte Eingaben liegen weiter auseinander.
      await Future<void>.delayed(const Duration(milliseconds: 3));
      await daos.stool.add(child.id, DateTime.utc(2026, 1, 5), field);
    }
    await daos.stool.add(child.id, DateTime.utc(2026, 1, 4), 1);
    expect([for (final o in await daos.stool.watchForChild(child.id).first) o.colorIndex], [2, 6, 3, 1]);
  });

  test('Löschen: Zeile weg, in der Outbox nur ein Löschvermerk ohne Inhalt', () async {
    final child = await daos.children.create(firstName: 'Mo', birthDate: DateTime.utc(2026));
    final note = await daos.notes.add(child.id, 'Geheime Frage');
    await daos.notes.remove(note.id);
    await daos.notes.remove(note.id);
    expect(await db.select(db.notes).get(), isEmpty);
    final log = await db.select(db.outbox).get();
    expect(log.map((e) => (e.entity, e.op)), [('child', 'upsert'), ('note', 'delete')]);
    expect(jsonDecode(log.last.payload), {'id': note.id});
  });

  test('Outbox hält je Datensatz nur den letzten Stand', () async {
    final child = await daos.children.create(firstName: 'Ria', birthDate: DateTime.utc(2026));
    final exam = await daos.examinations.ensure(child.id, 'U3');
    await daos.examinations.save(exam.copyWith(remarks: const Value('Alter Befund')));
    final latest = await daos.examinations.save(exam.copyWith(remarks: const Value('Neuer Befund')));
    final log = await db.select(db.outbox).get();
    expect(log.map((e) => e.entity), ['child', 'examination']);
    expect(log.map((e) => e.payload).join(), isNot(contains('Alter Befund')));
    expect(log.last.hlc, latest.updatedAt);
  });

  test('Rollback einer Transaktion hinterlässt keine Outbox-Einträge', () async {
    final child = await daos.children.create(firstName: 'Ola', birthDate: DateTime.utc(2026));
    await expectLater(
      daos.transaction(() async {
        final exam = await daos.examinations.ensure(child.id, 'U6');
        await daos.examinations.setFinding(exam.id, 'x.flag', true);
        throw StateError('Absturz mitten im Speichern');
      }),
      throwsStateError,
    );
    expect(await db.select(db.examinations).get(), isEmpty);
    expect(await db.select(db.findings).get(), isEmpty);
    expect(await daos.outbox.pendingCount(), 1, reason: 'nur das Anlegen des Kindes');
  });

  test('applyFindings schreibt nur Änderungen', () async {
    final child = await daos.children.create(firstName: 'Pia', birthDate: DateTime.utc(2026));
    final exam = await daos.examinations.ensure(child.id, 'U7');
    await daos.examinations.applyFindings(exam.id, {'a': true, 'b': 'x'});
    final before = await daos.outbox.maxSeq();
    await daos.examinations.applyFindings(exam.id, {'a': true, 'c': true});
    expect(await daos.examinations.findingsOf(exam.id), {'a': true, 'c': true});
    expect(await daos.outbox.maxSeq(), before + 2, reason: 'b entfernt, c neu – a unverändert');
  });

  test('HLC empfängt fremde Zeitstempel und bleibt monoton', () {
    var now = 1000;
    final clock = Hlc('a', now: () => now);
    final first = clock.next();
    clock.receive(Hlc.format(5000, 3, 'b'));
    final second = clock.next();
    expect(second.compareTo(first) > 0, isTrue);
    expect(Hlc.parse(second).$1, 5000);
    now = 6000;
    expect(Hlc.parse(clock.next()), (6000, 0));
  });
}
