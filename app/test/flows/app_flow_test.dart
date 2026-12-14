import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/router.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/dental/data/teeth_repository.dart';
import 'package:uheft/features/examination/application/exam_form.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';
import 'package:uheft/features/stool_card/data/stool_repository.dart';

import '../helpers/test_app.dart';

/// Formular, das sich nicht lesen lässt.
class _BrokenLoad extends LoadExamForm {
  const new(super.daos);

  @override
  Future<StoredExam> call({
    required String childId,
    required ExamDefinition def,
    required DateTime today,
    DateRange? tolerance,
  }) => Future.error(StateError('kaputt'));
}

void main() {
  testWidgets('ohne Kind: Onboarding; mit Kind: Übersicht', (tester) async {
    final app = await TestApp.create();
    await app.pump(tester);
    expect(find.text('Kind anlegen'), findsOneWidget);

    await app.addChild(tester);
    await TestApp.settle(tester);
    expect(find.text('Steht als Nächstes an'), findsOneWidget);
    expect(find.text('Mia'), findsWidgets);
    await app.dispose(tester);
  });

  testWidgets('Untersuchung eintragen speichert Körpermaße atomar', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(tester);

    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    unawaited(container.read(routerProvider).push(Routes.examEdit('U4')));
    await TestApp.settle(tester);
    expect(find.text('U4 eintragen'), findsOneWidget);

    // Datum liegt außerhalb des U4-Zeitraums → muss gesetzt werden; ohne Datum meldet das Formular einen Fehler.
    await tester.enterText(find.widgetWithText(TextField, 'Gewicht'), '5890');
    await tester.tap(find.text('Speichern'));
    await tester.pump();
    expect(find.text('Bitte das Datum der Untersuchung eintragen.'), findsOneWidget);
    await TestApp.settle(tester);

    expect(await tester.runAsync(() => app.daos.examinations.one(child.id, 'U4')), isNull);

    // Datum im Dialog eintippen – mit führender Null, wie in Deutschland üblich.
    await tester.tap(find.text('Datum der Untersuchung'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '20.07.2026');
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('20.07.2026'), findsOneWidget);

    await tester.tap(find.text('Speichern'));
    await TestApp.settle(tester);
    final exam = await tester.runAsync(() => app.daos.examinations.one(child.id, 'U4'));
    expect(exam?.performedDate, DateTime.utc(2026, 7, 20));
    final m = await tester.runAsync(() => app.daos.measurements.forExamination(exam!.id));
    expect(m?.weightG, 5890);
    expect(find.text('U4 eintragen'), findsNothing, reason: 'nach dem Speichern zurück');
    await app.dispose(tester);
  });

  testWidgets('Lesefehler: Meldung statt scheinbar offener Untersuchungen', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(
      tester,
      extra: [
        examinationsProvider(child.id).overrideWith((ref) => Stream<List<Examination>>.error(StateError('kaputt'))),
      ],
    );
    expect(find.text(AsyncGate.errorTitle), findsOneWidget);
    expect(find.text('Steht als Nächstes an'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('Lesefehler: auch Unterseiten zeigen die Meldung statt leerer Listen', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(
      tester,
      extra: [
        stoolProvider(child.id).overrideWith((ref) => Stream<List<StoolObservation>>.error(StateError('kaputt'))),
        teethProvider(child.id).overrideWith((ref) => Stream<List<Tooth>>.error(StateError('kaputt'))),
        loadExamFormProvider.overrideWithValue(_BrokenLoad(app.daos)),
      ],
    );
    expect(find.text('Steht als Nächstes an'), findsOneWidget, reason: 'die Hauptdaten sind lesbar');
    final router = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).read(routerProvider);
    for (final route in [Routes.stool, Routes.teeth, Routes.examEdit('U5')]) {
      unawaited(router.push(route));
      await TestApp.settle(tester);
      expect(find.text(AsyncGate.errorTitle), findsOneWidget, reason: route);
      router.pop();
      await TestApp.settle(tester);
    }
    await app.dispose(tester);
  });

  testWidgets('Lesefehler bei Fragen oder Maßen: Übersicht, Wachstum und Fragen melden ihn', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(
      tester,
      extra: [notesProvider(child.id).overrideWith((ref) => Stream<List<Note>>.error(StateError('kaputt')))],
    );
    expect(find.text(AsyncGate.errorTitle), findsOneWidget);
    final router = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)).read(routerProvider);
    for (final route in [Routes.notes(), Routes.card]) {
      unawaited(router.push(route));
      await TestApp.settle(tester);
      expect(find.text(AsyncGate.errorTitle), findsWidgets, reason: route);
      router.pop();
      await TestApp.settle(tester);
    }
    await app.dispose(tester);
  });

  testWidgets('Termin vorbei: „Keine Auffälligkeiten“ direkt in der Übersicht', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await tester.runAsync(() async {
      final exam = await app.daos.examinations.ensure(child.id, 'U5');
      await app.daos.examinations.save(exam.copyWith(plannedDate: Value(DateTime.utc(2026, 10))));
    });
    await app.pump(tester);

    expect(find.text('Wie war die U5?'), findsOneWidget);
    await tester.tap(find.text('Keine Auffälligkeiten'));
    await TestApp.settle(tester);

    final exam = await tester.runAsync(() => app.daos.examinations.one(child.id, 'U5'));
    expect(exam!.performedDate, DateTime.utc(2026, 10));
    expect(exam.noFindings, isTrue);
    expect(find.text('Wie war die U5?'), findsNothing);
    expect(find.text('Rückgängig'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Fortschritt führt in den passenden Filter der Vorsorge', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);

    final dental = find.text('Zahnarzt');
    await tester.scrollUntilVisible(dental, 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('U-Untersuchungen'), findsOneWidget);
    expect(find.text('Impfungen bis heute'), findsOneWidget);
    await tester.ensureVisible(dental);
    await tester.pumpAndSettle();
    await tester.tap(dental);
    await TestApp.settle(tester);

    final chip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Zahnarzt'));
    expect(chip.selected, isTrue);
    expect(find.text('U5'), findsNothing, reason: 'nur Zahnarzt-Untersuchungen');
    await app.dispose(tester);
  });

  testWidgets('Untersuchung auslassen aus der Übersicht – mit Rückgängig', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(tester);

    await tester.tap(find.text('Auslassen').first);
    await tester.pumpAndSettle();
    expect(find.text('U5 auslassen?'), findsOneWidget, reason: 'erst nach Rückfrage');
    await tester.tap(find.widgetWithText(FilledButton, 'Auslassen'));
    await TestApp.settle(tester);
    final skipped = (await tester.runAsync(() => app.daos.examinations.watchForChild(child.id).first))!
        .where((e) => e.declined)
        .toList();
    expect(skipped, hasLength(1));
    expect(find.text('Rückgängig'), findsOneWidget);
    // Ausgelassenes bleibt grau sichtbar und lässt sich zurückholen.
    final restore = find.text('Zurückholen');
    await tester.scrollUntilVisible(restore, 200, scrollable: find.byType(Scrollable).first);
    expect(restore, findsOneWidget);

    await tester.tap(find.text('Rückgängig'));
    await TestApp.settle(tester);
    final again = (await tester.runAsync(() => app.daos.examinations.watchForChild(child.id).first))!;
    expect(again.where((e) => e.declined), isEmpty);
    await app.dispose(tester);
  });
}

void unawaited(Future<void>? f) {}
