import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';
import 'package:uheft/features/stool_card/data/stool_repository.dart';

/// Einträge lassen sich direkt ändern (Antippen = Bearbeiten).
void main() {
  late AppDatabase db;
  late Daos daos;
  late String childId;

  setUp(() async {
    db = AppDatabase.memory();
    daos = Daos(db, Hlc('t'));
    childId = (await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30))).id;
  });
  tearDown(() => db.close());

  test('Notiz: Text ändern, leerer Text löscht', () async {
    final repo = NotesRepository(daos.notes);
    await repo.add(childId, 'Schläft schlecht');
    final note = (await repo.watchForChild(childId).first).single;
    await repo.updateBody(note, '  Schläft schlecht ein  ');
    expect((await repo.watchForChild(childId).first).single.body, 'Schläft schlecht ein');
    await repo.updateBody(note, ' ');
    expect(await repo.watchForChild(childId).first, isEmpty);
  });

  test('Stuhlkarte: Datum und Farbe ändern', () async {
    final repo = StoolRepository(daos.stool);
    await repo.add(childId, DateTime.utc(2026, 4, 2), 2);
    final entry = (await repo.watchForChild(childId).first).single;
    await repo.update(entry, date: DateTime.utc(2026, 4, 3), colorIndex: 6);
    final changed = (await repo.watchForChild(childId).first).single;
    expect((changed.date, changed.colorIndex), (DateTime.utc(2026, 4, 3), 6));
  });

  test('Messung aus einer Untersuchung bleibt beim Ändern mit ihr verknüpft', () async {
    final exam = await daos.examinations.ensure(childId, 'U4');
    final m = await daos.measurements.save(
      childId: childId,
      examinationId: exam.id,
      date: DateTime.utc(2026, 7),
      weightG: 6000,
    );
    await MeasurementsRepository(daos.measurements)
        .save(id: m.id, examinationId: m.examinationId, childId: childId, date: m.date, weightG: 6100);
    final stored = await daos.measurements.forExamination(exam.id);
    expect((stored?.id, stored?.weightG), (m.id, 6100));
  });
}
