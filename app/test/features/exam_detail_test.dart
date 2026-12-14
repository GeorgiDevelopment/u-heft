import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/features/examination/presentation/exam_detail_screen.dart';
import 'package:uheft/features/growth/application/growth_reference.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  /// Widget-Baum abbauen und Drifts verzögertes Stream-Aufräumen abwarten,
  /// sonst meldet flutter_test einen offenen Timer.
  Future<void> dispose(WidgetTester tester, AppDatabase db) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  }

  /// Datenbank-Streams brauchen echte Zeit.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  Future<Examination> stored(WidgetTester tester, AppDatabase db) async =>
      (await tester.runAsync(() => db.select(db.examinations).getSingle()))!;

  Future<AppDatabase> pumpDetail(
    WidgetTester tester,
    String examId,
    Examination Function(Examination) edit, {
    Map<String, Object?> findings = const {},
  }) async {
    // Telefongröße – die Auswahl-Sheets sind höher als die 600 px des Standard-Testfensters.
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = AppDatabase.memory();
    final daos = Daos(db, Hlc('t'));
    late Child child;
    await tester.runAsync(() async {
      child = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 15), sex: 'f');
      final exam = await daos.examinations.ensure(child.id, examId);
      await daos.examinations.save(edit(exam));
      await daos.examinations.applyFindings(exam.id, findings);
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          daosProvider.overrideWithValue(daos),
          todayProvider.overrideWithValue(DateTime.utc(2026, 10, 2)),
          growthReferenceProvider.overrideWith((ref) async => null),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: ExamDetailScreen(examId: examId, initialTab: 0),
        ),
      ),
    );
    await settle(tester);
    return db;
  }

  testWidgets('Ergebnis mit leeren Ja/Nein-Feldern stürzt nicht ab', (tester) async {
    final db = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(performedDate: Value(DateTime.utc(2026, 10, 2)), noFindings: const Value(true)),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Keine Auffälligkeiten'), findsOneWidget);
    expect(find.text('Entwicklung altersgemäß'), findsNothing);
    await dispose(tester, db);
  });

  testWidgets('eingetragene Ja/Nein-Felder werden angezeigt', (tester) async {
    final db = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(
        performedDate: Value(DateTime.utc(2026, 10, 2)),
        developmentAgeAppropriate: const Value(true),
        vaccinationComplete: const Value(false),
        missingVaccinations: const Value('MMR'),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Entwicklung altersgemäß'), findsOneWidget);
    expect(find.text('MMR'), findsOneWidget);
    await dispose(tester, db);
  });
  testWidgets('Screening: Gesamtergebnis wie bei U-Untersuchungen, Rückmeldung „durchgeführt“', (tester) async {
    final db = await pumpDetail(tester, 'S_HIP', (e) => e);
    expect(find.text('Wie war das Hüftscreening?'), findsOneWidget);
    await tester.tap(find.text('Keine Auffälligkeiten'));
    await settle(tester);
    expect((await stored(tester, db)).noFindings, isTrue);
    expect(find.text('Hüftscreening am 02.10.2026 durchgeführt'), findsOneWidget);
    expect(find.text('Keine Auffälligkeiten'), findsOneWidget, reason: 'Gesamtergebnis im Abschnitt Ergebnis');
    await dispose(tester, db);
  });

  testWidgets('nicht erreichte Entwicklungsschritte stehen unter „Noch nicht erreicht“', (tester) async {
    final db = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(performedDate: Value(DateTime.utc(2026, 10, 2)), noFindings: const Value(true)),
      findings: {'u5.dev.gross_motor.milestone': true},
    );
    expect(find.text('Noch nicht erreicht'), findsOneWidget);
    await dispose(tester, db);
  });

  testWidgets('J1: keine Heftseiten, kein Scan, Hinweis auf die Praxis', (tester) async {
    final db = await pumpDetail(tester, 'J1', (e) => e);
    expect(tester.takeException(), isNull);
    expect(find.text('Heftseiten'), findsNothing);
    expect(find.byType(TabBar), findsNothing, reason: 'nur ein Bereich');
    await tester.dragUntilVisible(find.text('Ergebnis'), find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ergebnis'));
    await tester.pumpAndSettle();
    expect(find.text('Heftseiten scannen'), findsNothing);
    expect(find.textContaining('nicht im gelben Heft'), findsOneWidget);
    expect(find.text('Selbst eintragen'), findsOneWidget);
    await dispose(tester, db);
  });

  testWidgets('J1 erledigt: ohne Gesamtergebnis des Hefts', (tester) async {
    final db = await pumpDetail(tester, 'J1', (e) => e.copyWith(performedDate: Value(DateTime.utc(2026, 10, 2))));
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Durchgeführt am 02.10.2026'), findsOneWidget);
    expect(find.text('Keine Auffälligkeiten'), findsNothing);
    // Hinweis steht hinter dem (i) statt dauerhaft unter dem Ergebnis.
    expect(find.textContaining('Befunde der J1 bleiben in der Praxis'), findsNothing);
    await tester.tap(find.byTooltip('Info: J1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Befunde der J1 bleiben in der Praxis'), findsOneWidget);
    await dispose(tester, db);
  });

  testWidgets('Datum oben direkt ändern – ohne Formular', (tester) async {
    final db = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(performedDate: Value(DateTime.utc(2026, 10, 2)), noFindings: const Value(true)),
    );
    await tester.tap(find.text('Durchgeführt am 02.10.2026'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('Übernehmen'));
    await settle(tester);
    expect((await stored(tester, db)).performedDate, DateTime.utc(2026, 10));
    expect(find.text('Durchgeführt am 01.10.2026'), findsOneWidget);
    await dispose(tester, db);
  });

  testWidgets('Ohne Termin: oben eintragen, im Sheet auslassen, zurückholen', (tester) async {
    final db = await pumpDetail(tester, 'U6', (e) => e);
    expect(find.text('Termin eintragen'), findsOneWidget);
    await tester.tap(find.text('Termin eintragen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auslassen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await settle(tester);
    expect((await stored(tester, db)).declined, isFalse, reason: 'Abbrechen lässt alles, wie es ist');

    await tester.tap(find.text('Termin eintragen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Auslassen'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Auslassen'));
    await settle(tester);
    expect((await stored(tester, db)).declined, isTrue);
    expect(find.text('Ausgelassen'), findsOneWidget);

    await tester.tap(find.text('Zurückholen'));
    await settle(tester);
    expect((await stored(tester, db)).declined, isFalse);
    expect(find.text('Termin eintragen'), findsOneWidget);
    await dispose(tester, db);
  });

  testWidgets('Reihenfolge: erst Vorbereitung offen, nach der Untersuchung das Ergebnis', (tester) async {
    final db = await pumpDetail(tester, 'U6', (e) => e);
    expect(find.text('Worum geht es?'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Ergebnis'), find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Selbst eintragen'), findsNothing, reason: 'Ergebnis ist zugeklappt');
    await dispose(tester, db);

    final passed = await pumpDetail(tester, 'U5', (e) => e.copyWith(plannedDate: Value(DateTime.utc(2026, 10))));
    expect(find.text('Selbst eintragen'), findsOneWidget, reason: 'Termin erreicht: Ergebnis steht offen oben');
    expect(find.text('Worum geht es?'), findsNothing);
    await dispose(tester, passed);

    final done = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(performedDate: Value(DateTime.utc(2026, 10, 2)), noFindings: const Value(true)),
    );
    expect(tester.getTopLeft(find.text('Ergebnis')).dy, lessThan(tester.getTopLeft(find.text('Vorbereitung')).dy));
    expect(find.text('Keine Auffälligkeiten'), findsOneWidget);
    expect(find.text('Worum geht es?'), findsNothing, reason: 'Vorbereitung ist zugeklappt');
    await dispose(tester, done);
  });

  testWidgets('Termin vorbei: ein Tipp übernimmt das Termindatum', (tester) async {
    final db = await pumpDetail(tester, 'U5', (e) => e.copyWith(plannedDate: Value(DateTime.utc(2026, 10))));
    expect(find.text('Am 01.10.2026 stattgefunden?'), findsOneWidget);
    await tester.tap(find.text('Keine Auffälligkeiten'));
    await settle(tester);
    final exam = await stored(tester, db);
    expect(exam.performedDate, DateTime.utc(2026, 10));
    expect(exam.plannedDate, DateTime.utc(2026, 10), reason: 'der Termin bleibt erhalten');
    expect(find.text('Durchgeführt am 01.10.2026'), findsOneWidget);
    expect(find.text('Am 01.10.2026 stattgefunden?'), findsNothing);
    await dispose(tester, db);
  });

  testWidgets('Termin vorbei: „Anderer Tag“ nimmt das gewählte Datum', (tester) async {
    final db = await pumpDetail(tester, 'U5', (e) => e.copyWith(plannedDate: Value(DateTime.utc(2026, 10, 2))));
    await tester.tap(find.text('Anderer Tag'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1'));
    await tester.pump();
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Am 01.10.2026 stattgefunden?'), findsOneWidget);
    await tester.tap(find.text('Keine Auffälligkeiten'));
    await settle(tester);
    expect((await stored(tester, db)).performedDate, DateTime.utc(2026, 10));
    await dispose(tester, db);
  });

  testWidgets('Termin entfernen: Untersuchung bleibt vorgesehen, Rückgängig stellt ihn wieder her', (tester) async {
    final db = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(plannedDate: Value(DateTime.utc(2026, 10, 12)), plannedTime: const Value('09:30')),
    );
    await tester.tap(find.text('Geplant: 12.10.2026, 09:30 Uhr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Termin entfernen'));
    await settle(tester);

    var exam = await stored(tester, db);
    expect(exam.plannedDate, isNull);
    expect(exam.plannedTime, isNull);
    expect(exam.declined, isFalse, reason: 'nicht ausgelassen');
    expect(find.text('Termin eintragen'), findsOneWidget);

    await tester.tap(find.text('Rückgängig'));
    await settle(tester);
    exam = await stored(tester, db);
    expect(exam.plannedDate, DateTime.utc(2026, 10, 12));
    expect(exam.plannedTime, '09:30');
    await dispose(tester, db);
  });

  testWidgets('Ohne Termin gibt es nichts zu entfernen', (tester) async {
    final db = await pumpDetail(tester, 'U6', (e) => e);
    await tester.tap(find.text('Termin eintragen'));
    await tester.pumpAndSettle();
    expect(find.text('Termin entfernen'), findsNothing);
    expect(find.text('Auslassen'), findsOneWidget);
    Navigator.of(tester.element(find.text('Termin U6'))).pop();
    await tester.pumpAndSettle();
    await dispose(tester, db);
  });

  testWidgets('Geplanter Termin zeigt noch keine Ergebnis-Buttons', (tester) async {
    final db = await pumpDetail(
      tester,
      'U5',
      (e) => e.copyWith(plannedDate: Value(DateTime.utc(2026, 10, 12)), plannedTime: const Value('09:30')),
    );
    expect(find.text('Geplant: 12.10.2026, 09:30 Uhr'), findsOneWidget);
    expect(find.text('In Kalender übernehmen'), findsOneWidget);
    expect(find.text('Keine Auffälligkeiten'), findsNothing);
    expect(find.text('Anderer Tag'), findsNothing);
    await dispose(tester, db);
  });
}
