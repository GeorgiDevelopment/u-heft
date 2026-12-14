import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/examination/application/exam_form.dart';

void main() {
  late AppDatabase db;
  late Daos daos;
  late Child child;
  final u1 = examDefinition('U1');
  final u4 = examDefinition('U4');

  setUp(() async {
    db = AppDatabase.memory();
    daos = Daos(db, Hlc('t'));
    child = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30));
  });
  tearDown(() => db.close());

  test('Speichern und wieder laden', () async {
    await SaveExamination(daos).call(
      childId: child.id,
      def: u4,
      form: ExamFormData(
        performedDate: DateTime.utc(2026, 7, 20),
        practice: ' Praxis Sonnenschein ',
        noFindings: true,
        weight: '5890',
        length: '61',
        head: '40',
        findings: const {'u4.exam.skin.icterus': true},
      ),
    );
    final stored = await LoadExamForm(daos).call(childId: child.id, def: u4, today: DateTime.utc(2026, 10, 4));
    expect(stored.form.practice, 'Praxis Sonnenschein');
    expect(stored.form.weight, '5890');
    expect(stored.form.length, '61');
    expect(stored.form.head, '40');
    expect(stored.form.findings, {'u4.exam.skin.icterus': true});
    expect(stored.measurement?.weightG, 5890);
  });

  test('bricht das Speichern ab, bleibt alles unverändert (eine Transaktion)', () async {
    final before = await daos.outbox.pendingCount();
    // Körpermaße ohne Datum: die Prüfung im Formular verhindert das sonst –
    // hier simuliert es einen Fehler mitten im Speichern.
    await expectLater(
      SaveExamination(daos).call(
        childId: child.id,
        def: u4,
        form: const ExamFormData(practice: 'Praxis', weight: '5890', findings: {'u4.exam.skin.icterus': true}),
      ),
      throwsA(isA<TypeError>()),
    );
    expect(await db.select(db.examinations).get(), isEmpty);
    expect(await db.select(db.findings).get(), isEmpty);
    expect(await daos.outbox.pendingCount(), before);
  });

  test('Körpermaße leeren löscht die Messung', () async {
    final save = SaveExamination(daos);
    await save.call(
      childId: child.id,
      def: u4,
      form: ExamFormData(performedDate: DateTime.utc(2026, 7, 20), weight: '5890'),
    );
    final first = await LoadExamForm(daos).call(childId: child.id, def: u4, today: DateTime.utc(2026, 10, 4));
    await save.call(
      childId: child.id,
      def: u4,
      form: ExamFormData(performedDate: DateTime.utc(2026, 7, 20)),
      measurement: first.measurement,
    );
    final second = await LoadExamForm(daos).call(childId: child.id, def: u4, today: DateTime.utc(2026, 10, 4));
    expect(second.measurement, isNull);
  });

  test('Erreichter Termin wird als Datum vorgeschlagen, ein künftiger nicht', () async {
    final exam = await daos.examinations.ensure(child.id, 'U4');
    final today = DateTime.utc(2026, 10, 4);

    await daos.examinations.save(exam.copyWith(plannedDate: Value(DateTime.utc(2026, 10))));
    var stored = await LoadExamForm(daos).call(childId: child.id, def: u4, today: today);
    expect(stored.form.performedDate, DateTime.utc(2026, 10));

    await daos.examinations.save(exam.copyWith(plannedDate: Value(DateTime.utc(2026, 10, 20))));
    stored = await LoadExamForm(daos).call(childId: child.id, def: u4, today: today);
    expect(stored.form.performedDate, isNull);
  });

  test('Datum nur im Zeitraum vorschlagen, Altfelder übernehmen', () async {
    final exam = await daos.examinations.ensure(child.id, 'U1');
    await daos.examinations.setFinding(exam.id, 'u1.other.vitamin_k.given', 'ja');
    final stored = await LoadExamForm(daos).call(
      childId: child.id,
      def: u1,
      today: DateTime.utc(2026, 10, 4),
      tolerance: u1.effectiveTolerance.resolve(child.birthDate),
    );
    expect(stored.form.performedDate, isNull, reason: 'U1 ist lange vorbei');
    expect(stored.form.vitaminK, isTrue);
    expect(stored.form.findings.containsKey('u1.other.vitamin_k.given'), isFalse);
  });
}
