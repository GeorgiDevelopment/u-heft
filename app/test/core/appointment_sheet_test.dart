import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/appointment_sheet.dart';
import 'package:uheft/domain/time/age_window.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  /// Öffnet das Sheet (heute: 04.10.2026, Empfehlung 15.–31.10.) und liefert das Ergebnis nach [act].
  Future<AppointmentResult?> run(
    WidgetTester tester,
    Future<void> Function() act, {
    String? time,
    bool allowSkip = false,
    bool allowRemove = false,
    DateRange? possible,
    Size size = const Size(1080, 2400),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    AppointmentResult? result;
    var closed = false;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [todayProvider.overrideWithValue(DateTime.utc(2026, 10, 4))],
        child: MaterialApp(
          locale: const Locale('de'),
          supportedLocales: const [Locale('de')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: Consumer(
            builder: (context, ref, _) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showAppointmentSheet(
                    context,
                    ref,
                    title: 'Termin U6',
                    recommended: DateRange(DateTime.utc(2026, 10, 15), DateTime.utc(2026, 10, 31)),
                    initialTime: time,
                    possible: possible,
                    first: DateTime.utc(2026, 3, 30),
                    allowSkip: allowSkip,
                    allowRemove: allowRemove,
                  );
                  closed = true;
                },
                child: const Text('öffnen'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    await act();
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    return result;
  }

  testWidgets('Tag außerhalb der Empfehlung wählbar, Uhrzeit immer dabei', (tester) async {
    final result = await run(tester, () async {
      expect(find.text('Oktober 2026'), findsOneWidget);
      expect(find.text('Tag wählen'), findsOneWidget, reason: 'ohne Tag kein Speichern');
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('Termin am 08.10.2026 speichern'));
    });
    expect(result, AppointmentPicked(DateTime.utc(2026, 10, 8), '09:00'));
  });

  testWidgets('Vorhandene Uhrzeit bleibt, vergangener Tag ist wählbar', (tester) async {
    final result = await run(tester, () async {
      expect(find.text('Auslassen'), findsNothing, reason: 'nur mit allowSkip');
      await tester.tap(find.text('2'));
      await tester.pump();
      expect(find.text('War am 02.10.2026 – speichern'), findsOneWidget);
      await tester.tap(find.textContaining('speichern'));
    }, time: '14:30');
    expect(result, AppointmentPicked(DateTime.utc(2026, 10, 2), '14:30'));
  });

  testWidgets('Vor der Geburt gesperrt', (tester) async {
    final result = await run(tester, () async {
      await tester.tap(find.text('Oktober 2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2026'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mär'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('29'));
      await tester.pump();
      expect(find.text('Tag wählen'), findsOneWidget, reason: '29.03. liegt vor der Geburt');
      await tester.tap(find.text('30'));
      await tester.pump();
      await tester.tap(find.textContaining('speichern'));
    });
    expect(result, AppointmentPicked(DateTime.utc(2026, 3, 30), '09:00'));
  });

  testWidgets('Uhrzeit am Drehrad ändern', (tester) async {
    final result = await run(tester, () async {
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.drag(find.text('09').first, const Offset(0, -80));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('speichern'));
    });
    expect(result, AppointmentPicked(DateTime.utc(2026, 10, 20), '11:00'));
  });

  testWidgets('Auslassen', (tester) async {
    final result = await run(tester, () => tester.tap(find.text('Auslassen')), allowSkip: true);
    expect(result, isA<AppointmentSkipped>());
  });

  testWidgets('Sheet lässt oben Platz, auch mit beiden Knöpfen, und lässt sich überall wegwischen', (tester) async {
    final result = await run(tester, allowRemove: true, allowSkip: true, () async {
      final window = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      expect(tester.getTopLeft(find.byType(BottomSheet)).dy, greaterThan(window * 0.1));
      // Mitten im Kalender, nicht nur am Griff: Passt alles, scrollt nichts und das Wischen schließt das Sheet.
      await tester.drag(find.text('Oktober 2026'), const Offset(0, 600));
    });
    expect(result, isNull);
  });

  testWidgets('Kleiner Bildschirm: Inhalt scrollt, wischen am Kopf schließt trotzdem', (tester) async {
    final result = await run(tester, allowRemove: true, allowSkip: true, size: const Size(800, 1420), () async {
      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.byType(BottomSheet)).dy, greaterThanOrEqualTo(0));
      await tester.drag(find.text('Termin U6'), const Offset(0, 500));
    });
    expect(result, isNull);
  });

  testWidgets('Termin entfernen: nur mit allowRemove, getrennt vom Auslassen', (tester) async {
    await run(tester, () async {
      expect(find.text('Termin entfernen'), findsNothing);
      Navigator.of(tester.element(find.text('Termin U6'))).pop();
    });

    final result = await run(tester, allowRemove: true, allowSkip: true, () async {
      expect(find.text('Auslassen'), findsOneWidget);
      await tester.tap(find.text('Termin entfernen'));
    });
    expect(result, isA<AppointmentRemoved>());
  });

  testWidgets('Schließen ohne Speichern liefert nichts', (tester) async {
    final result = await run(tester, () async {
      await tester.tapAt(const Offset(10, 10));
    });
    expect(result, isNull);
  });

  testWidgets('„Noch möglich“ markiert, begrenzt aber nicht', (tester) async {
    final result = await run(tester, () async {
      expect(find.text('Noch möglich bis 10.11.2026'), findsOneWidget);
      expect(find.text('noch möglich'), findsOneWidget, reason: 'Legende');
      await tester.tap(find.byTooltip('Nächster Monat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20'));
      await tester.pump();
      await tester.tap(find.textContaining('speichern'));
    }, possible: DateRange(DateTime.utc(2026, 10, 15), DateTime.utc(2026, 11, 10)));
    expect(result, AppointmentPicked(DateTime.utc(2026, 11, 20), '09:00'), reason: 'nach der Toleranz wählbar');
  });

  testWidgets('Ohne zusätzlichen Zeitraum keine Legende „noch möglich“', (tester) async {
    await run(tester, () async {
      expect(find.text('noch möglich'), findsNothing);
      expect(find.textContaining('Noch möglich'), findsNothing);
      await tester.tapAt(const Offset(10, 10));
    }, possible: DateRange(DateTime.utc(2026, 10, 15), DateTime.utc(2026, 10, 31)));
  });
}
