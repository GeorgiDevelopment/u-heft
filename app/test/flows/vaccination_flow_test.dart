import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/router.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

import '../helpers/test_app.dart';

void main() {
  Future<void> go(WidgetTester tester, String location) async {
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    container.read(routerProvider).go(location);
    await TestApp.settle(tester);
  }

  testWidgets('Impfung eintragen: 6-fach, Datum, Charge, Speichern → Plan aktualisiert', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester); // geboren 30.03.2026, heute 04.10.2026
    await app.pump(tester);

    // Ohne Einträge wird nicht an Nachholbares erinnert.
    expect(find.textContaining('6-fach'), findsNothing);

    await go(tester, Routes.vaccinationNew(vaccines: ['six_in_one']));
    expect(
      tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, '6-fach')).value,
      isTrue,
      reason: 'vorausgewählt',
    );
    await tester.tap(find.byIcon(Icons.event_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '02.06.2026');
    await tester.tap(find.text('Übernehmen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weitere Angaben'));
    await tester.pumpAndSettle();
    final batch = find.widgetWithText(TextField, 'Chargennummer');
    await tester.scrollUntilVisible(
      batch,
      200,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last,
    );
    await tester.enterText(batch, 'AB123');
    await tester.tap(find.text('Speichern'));
    await TestApp.settle(tester);

    final entries = await tester.runAsync(() => app.daos.vaccinations.watchForChild(child.id).first);
    expect(entries!.single.vaccine, 'six_in_one');
    expect(entries.single.batchNumber, 'AB123');
    expect(entries.single.date, DateTime.utc(2026, 6, 2));

    await go(tester, Routes.vaccinations);
    expect(find.text('6-fach'), findsWidgets);
    final listed = find.textContaining('Ch.-B. AB123');
    await tester.scrollUntilVisible(
      listed,
      300,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last,
    );
    expect(listed, findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Termin mit 2 Monaten: fällige Impfstoffe sind angehakt, ein Speichern trägt alle ein', (tester) async {
    final app = await TestApp.create();
    // Heute 04.10.2026 → 2 Monate alt: 6-fach, Pneumokokken, Meningokokken B jetzt empfohlen.
    final child = (await tester.runAsync(
      () => app.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2026, 8)),
    ))!;
    await app.pump(tester);

    await go(tester, Routes.vaccinationNew());
    for (final name in ['6-fach', 'Pneumokokken', 'Meningokokken B']) {
      expect(tester.widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, name)).value, isTrue, reason: name);
    }
    expect(find.text('MMR'), findsNothing, reason: 'nicht fällige Impfstoffe stehen eingeklappt darunter');
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Meningokokken B'));
    await tester.pump();
    await tester.tap(find.textContaining('Impfungen speichern'));
    await TestApp.settle(tester);

    final entries = await tester.runAsync(() => app.daos.vaccinations.watchForChild(child.id).first);
    final vaccines = entries!.map((e) => e.vaccine).toList();
    expect(vaccines, containsAll(['six_in_one', 'pneumo']));
    expect(vaccines, isNot(contains('menb')), reason: 'abgewählt');
    expect(entries.map((e) => e.date).toSet(), {TestApp.today});
    await app.dispose(tester);
  });

  testWidgets('Funktion aus: keine Kachel, keine Erinnerungen, Route leitet um', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await tester.runAsync(() => app.daos.settings.write(AppSettings.vaccinations.key, '0'));
    await app.pump(tester);

    expect(find.byIcon(Icons.vaccines_outlined), findsNothing);
    await go(tester, Routes.more);
    expect(find.text('Impfungen'), findsNothing);
    await go(tester, Routes.vaccinations);
    expect(find.byTooltip('Impfungen eintragen'), findsNothing, reason: 'Umleitung auf „Mehr“');
    expect(find.text('Mehr'), findsWidgets);

    // Wieder einschalten → Kachel erscheint, Einträge wären erhalten geblieben.
    await tester.runAsync(() => app.daos.settings.write(AppSettings.vaccinations.key, '1'));
    await TestApp.settle(tester);
    expect(find.text('Impfungen'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Impftermin vorbei: „Wie geplant geimpft“ trägt die Impfung ein', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await tester.runAsync(
      () => app.daos.vaccinationAppointments.save(
        childId: child.id,
        date: DateTime.utc(2026, 10, 2),
        time: '10:00',
        doses: {const DoseKey('mmr', 1)},
      ),
    );
    await app.pump(tester);

    expect(find.text('Am 02.10.2026 geimpft?'), findsOneWidget);
    await tester.tap(find.text('Wie geplant geimpft'));
    await TestApp.settle(tester);

    final entries = await tester.runAsync(() => app.daos.vaccinations.watchForChild(child.id).first);
    expect(entries!.single.vaccine, 'mmr');
    expect(entries.single.date, DateTime.utc(2026, 10, 2));
    expect(await tester.runAsync(() => app.daos.vaccinationAppointments.watchForChild(child.id).first), isEmpty);
    await app.dispose(tester);
  });

  testWidgets('U-Termin und Impfung am selben Tag: zwei Karten, getrennt abzuschließen', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await tester.runAsync(() async {
      final u5 = await app.daos.examinations.ensure(child.id, 'U5');
      await app.daos.examinations.save(u5.copyWith(plannedDate: Value(DateTime.utc(2026, 10, 2))));
      await app.daos.vaccinationAppointments.save(
        childId: child.id,
        date: DateTime.utc(2026, 10, 2),
        time: '10:00',
        doses: {const DoseKey('mmr', 1)},
      );
    });
    await app.pump(tester);

    expect(find.text('Wie war die U5?'), findsOneWidget);
    expect(find.text('U5 + Impfungen'), findsNothing);
    expect(find.text('Wie geplant geimpft'), findsNothing, reason: 'Impfung hat ihre eigene Karte');
    expect(find.textContaining('Zusammen mit der U5'), findsWidgets);

    await tester.tap(find.text('Keine Auffälligkeiten'));
    await TestApp.settle(tester);
    final exam = await tester.runAsync(() => app.daos.examinations.one(child.id, 'U5'));
    expect(exam!.performedDate, DateTime.utc(2026, 10, 2));
    final open = await tester.runAsync(() => app.daos.vaccinationAppointments.watchForChild(child.id).first);
    expect(open, hasLength(1), reason: 'Impfung bleibt offen');

    expect(find.text('Am 02.10.2026 geimpft?'), findsOneWidget);
    await tester.tap(find.text('Wie geplant geimpft'));
    await TestApp.settle(tester);
    final entries = await tester.runAsync(() => app.daos.vaccinations.watchForChild(child.id).first);
    expect(entries!.single.vaccine, 'mmr');
    await app.dispose(tester);
  });

  testWidgets('Künftigen Impftermin entfernen, ohne einen neuen anzugeben', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await tester.runAsync(
      () => app.daos.vaccinationAppointments.save(
        childId: child.id,
        date: DateTime.utc(2026, 10, 20),
        time: '10:00',
        doses: {const DoseKey('mmr', 1)},
      ),
    );
    await app.pump(tester);
    await go(tester, Routes.vaccinationCalendar);
    await tester.tap(find.text('Nächster Termin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Termin ändern'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Termin entfernen'));
    await TestApp.settle(tester);

    final left = await tester.runAsync(() => app.daos.vaccinationAppointments.watchForChild(child.id).first);
    expect(left, isEmpty);
    expect(find.text(VaccinationTexts.appointmentRemoved), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Vorsorge: Impfungen in der Zeitleiste und als Filter', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);

    await go(tester, Routes.exams);
    expect(find.text('Impfungen · 11 Monate'), findsOneWidget);
    await go(tester, Routes.vaccinationCalendar);
    expect(find.byTooltip('Impfungen eintragen'), findsOneWidget);
    expect(find.text('Jetzt und bald'), findsNothing);
    await app.dispose(tester);
  });

  testWidgets('Nach Terminen: Termin einmal oben; je Impfstoff: Fortschritt und Termin je Dosis', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester); // geboren 30.03.2026, heute 04.10.2026
    await tester.runAsync(
      () => app.daos.vaccinationAppointments.save(
        childId: child.id,
        date: DateTime.utc(2026, 10, 20),
        time: '09:30',
        doses: {const DoseKey('six_in_one', 1)},
      ),
    );
    await app.pump(tester);
    await go(tester, Routes.vaccinationCalendar);

    // Standard: nach Terminen – der Termin steht genau einmal, in der Karte oben.
    expect(find.text('Nächster Termin'), findsOneWidget);
    expect(find.textContaining('20.10.2026, 09:30 Uhr'), findsOneWidget);
    expect(find.text('6-fach (1.)'), findsOneWidget);
    expect(find.text('Bisherige Impfungen sind eingetragen'), findsNothing, reason: 'Häkchen entfällt');

    // Umschalten: je Impfstoff, gemerkt in den Einstellungen.
    await tester.tap(find.byTooltip('Je Impfstoff'));
    await TestApp.settle(tester);
    expect(await tester.runAsync(() => app.daos.settings.read(AppSettings.vaccinationsBySeries.key)), '1');
    expect(find.text('1. Impfung: Termin am 20.10.2026, 09:30 Uhr'), findsOneWidget);
    expect(find.text('0 von 3'), findsWidgets);
    expect(find.byType(Chip), findsNothing, reason: 'keine Chips je Dosis mehr');

    await tester.tap(find.text('6-fach').first);
    await TestApp.settle(tester);
    expect(find.text('Termin am 20.10.2026, 09:30 Uhr'), findsOneWidget);
    expect(find.byTooltip('In Kalender übernehmen'), findsOneWidget, reason: 'Termin antippen ändert ihn');
    expect(find.text('Termin'), findsNWidgets(2), reason: '2. und 3. Impfung bekommen eigene Termine');
    await app.dispose(tester);
  });

  testWidgets('Impfung auslassen und wieder aufnehmen', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(tester);
    await go(tester, Routes.vaccinationCalendar);
    await tester.tap(find.byTooltip('Je Impfstoff'));
    await TestApp.settle(tester);
    final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last;
    final mmr = find.text('MMR');
    // In die Mitte holen – unten liegt der Button „Impfung eintragen“ darüber.
    Future<void> center() async {
      // Die Hinweisleiste nach dem Auslassen würde die letzte Karte verdecken.
      ScaffoldMessenger.of(tester.element(list)).removeCurrentSnackBar();
      await tester.scrollUntilVisible(mmr, 300, scrollable: list);
      await tester.runAsync(() => Scrollable.ensureVisible(tester.element(mmr.first), alignment: 0.4));
      await tester.pumpAndSettle();
    }

    await center();
    await tester.tap(mmr.first);
    await TestApp.settle(tester);
    await tester.tap(find.text('Impfung auslassen'));
    await TestApp.settle(tester);

    final key = AppSettings.skippedVaccinations(child.id).key;
    expect(await tester.runAsync(() => app.daos.settings.read(key)), '["mmr"]');
    await center();
    expect(find.text('Ausgelassen'), findsWidgets);

    await tester.tap(mmr.first);
    await TestApp.settle(tester);
    await tester.tap(find.text('Wieder aufnehmen'));
    await TestApp.settle(tester);
    expect(await tester.runAsync(() => app.daos.settings.read(key)), '[]');
    await app.dispose(tester);
  });

  testWidgets('Nach Terminen: zwei Impfungen am selben Tag in einer Karte, Eingetragenes unter „Erledigt“', (
    tester,
  ) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester); // geboren 30.03.2026, heute 04.10.2026
    await tester.runAsync(() async {
      await app.daos.vaccinations.save(
        childId: child.id,
        date: DateTime.utc(2026, 6, 2),
        vaccine: 'six_in_one',
        batchNumber: 'AB123',
      );
      await app.daos.vaccinationAppointments.save(
        childId: child.id,
        date: DateTime.utc(2026, 10, 21),
        time: '09:00',
        doses: {const DoseKey('pneumo', 1), const DoseKey('menb', 1)},
      );
    });
    await app.pump(tester);
    await go(tester, Routes.vaccinationCalendar);

    expect(find.text('Nächster Termin'), findsOneWidget);
    expect(find.textContaining('21.10.2026, 09:00 Uhr'), findsOneWidget, reason: 'ein Termin, eine Karte');
    expect(find.text('Pneumokokken (1.) · Meningokokken B (1.)'), findsOneWidget);

    final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last;
    final batch = find.textContaining('Ch.-B. AB123');
    await tester.scrollUntilVisible(batch, 300, scrollable: list);
    expect(find.text('Erledigt (1)'), findsOneWidget);
    expect(batch, findsOneWidget);
    await app.dispose(tester);
  });
}
