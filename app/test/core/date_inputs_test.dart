import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/date_inputs.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  /// Öffnet [open] (heute: 04.10.2026) und liefert das Ergebnis nach [act].
  Future<T?> run<T>(
    WidgetTester tester,
    Future<T?> Function(BuildContext context, WidgetRef ref) open,
    Future<void> Function() act,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    T? result;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [todayProvider.overrideWithValue(DateTime.utc(2026, 10, 4))],
        child: MaterialApp(
          locale: const Locale('de'),
          supportedLocales: const [Locale('de')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(onPressed: () async => result = await open(context, ref), child: const Text('öffnen')),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    await act();
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('Datum: Tag antippen, auch in der Zukunft', (tester) async {
    final result = await run(tester, (c, r) => pickDate(c, r, help: 'Gemessen am'), () async {
      expect(find.text('Gemessen am'), findsOneWidget);
      expect(find.text('Oktober 2026'), findsOneWidget);
      expect(find.text('Tag wählen'), findsOneWidget, reason: 'ohne Tag kein Übernehmen');
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.text('Übernehmen'));
    });
    expect(result, DateTime.utc(2026, 10, 20));
  });

  testWidgets('Datum: Jahr und Monat springen, vor dem ersten Tag gesperrt', (tester) async {
    final result = await run(tester, (c, r) => pickDate(c, r, first: DateTime.utc(2024, 3, 10)), () async {
      await tester.tap(find.text('Oktober 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2024'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Feb')).onPressed, isNull);
      await tester.tap(find.text('Mär'));
      await tester.pumpAndSettle();
      expect(find.text('März 2024'), findsOneWidget);
      await tester.tap(find.text('9'));
      await tester.pump();
      expect(find.text('Tag wählen'), findsOneWidget, reason: '09.03.2024 liegt vor dem ersten Tag');
      await tester.tap(find.text('12'));
      await tester.pump();
      await tester.tap(find.text('Übernehmen'));
    });
    expect(result, DateTime.utc(2024, 3, 12));
  });

  testWidgets('Datum eintippen, Fehler bei ungültiger Eingabe', (tester) async {
    final result = await run(tester, (c, r) => pickDate(c, r, last: DateTime.utc(2026, 10, 4)), () async {
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '05.10.2026');
      await tester.pump();
      expect(find.textContaining('Bitte zwischen'), findsOneWidget, reason: 'nach dem letzten Tag');
      await tester.enterText(find.byType(TextField), '02.06.26');
      await tester.pump();
      await tester.tap(find.text('Übernehmen'));
    });
    expect(result, DateTime.utc(2026, 6, 2));
  });

  testWidgets('Uhrzeit: Drehrad, Vorgabe bleibt ohne Drehen', (tester) async {
    expect(
      await run(tester, (c, _) => pickTime(c, initial: '14:30'), () => tester.tap(find.text('Übernehmen'))),
      '14:30',
    );
  });

  testWidgets('Uhrzeit: Stunde drehen', (tester) async {
    final result = await run(tester, (c, _) => pickTime(c), () async {
      expect(find.text('Uhrzeit'), findsOneWidget);
      await tester.drag(find.text('09').first, const Offset(0, -40));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Übernehmen'));
    });
    expect(result, '10:00');
  });
}
