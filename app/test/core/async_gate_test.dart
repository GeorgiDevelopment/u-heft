import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/widgets/common.dart';

void main() {
  Future<void> pump(WidgetTester tester, AsyncValue<void> state) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AsyncGate(state: state, child: const Text('Inhalt')),
      ),
    ),
  );

  testWidgets('Daten da: Inhalt', (tester) async {
    await pump(tester, const AsyncData<void>(null));
    expect(find.text('Inhalt'), findsOneWidget);
  });

  testWidgets('Laden: erst nach kurzer Zeit eine Ladeanzeige, nie der Inhalt', (tester) async {
    await pump(tester, const AsyncLoading<void>());
    expect(find.byType(CircularProgressIndicator), findsNothing, reason: 'schnelles Laden flackert nicht');
    expect(find.text('Inhalt'), findsNothing);
    await tester.pump(AsyncGate.spinnerDelay);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await pump(tester, const AsyncData<void>(null));
    expect(find.text('Inhalt'), findsOneWidget);
  });

  testWidgets('Fehler: Meldung statt Inhalt', (tester) async {
    await pump(tester, AsyncError<void>(StateError('kaputt'), StackTrace.empty));
    expect(find.text(AsyncGate.errorTitle), findsOneWidget);
    expect(find.text('Inhalt'), findsNothing);
  });
}
