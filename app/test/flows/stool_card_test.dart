import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';

import '../helpers/test_app.dart';

// Die Stuhlfarbkarte hält nur fest, welches Feld der Karte im Heft passt. Sie zeigt keine Farben und bewertet die
// Eingabe nicht – sonst wäre sie eine Diagnosehilfe (kein Medizinprodukt).
void main() {
  testWidgets('Stuhlfarbkarte speichert das Feld ohne Bewertung', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    await app.pump(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.stool);
    await TestApp.settle(tester);

    expect(find.text('Welches Feld der Karte im Heft passt?'), findsOneWidget);
    expect(find.textContaining('auffällig'), findsNothing);
    await tester.tap(find.text('6'));
    await TestApp.settle(tester);

    expect(find.byType(Dialog), findsNothing);
    expect(find.textContaining('Arzt'), findsNothing);
    expect(find.textContaining('auffällig'), findsNothing);
    expect(find.text('Feld 6'), findsOneWidget);
    final stored = await tester.runAsync(() => app.daos.stool.watchForChild(child.id).first);
    expect(stored!.single.colorIndex, 6);

    // Auch der Info-Text bewertet nicht und empfiehlt nichts.
    await tester.tap(find.byType(InfoButton));
    await TestApp.settle(tester);
    expect(find.textContaining('Karte im Heft'), findsWidgets);
    for (final word in _evaluative) {
      expect(find.textContaining(word), findsNothing, reason: word);
    }
    await app.dispose(tester);
  });

  testWidgets('Zähne: nur festhalten, keine Durchbruchszeiten oder Normalbereiche', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.teeth);
    await TestApp.settle(tester);

    expect(find.text('Welche Zähne sind da?'), findsOneWidget);
    expect(find.textContaining('Monate'), findsNothing);
    expect(find.textContaining('Wann kommen'), findsNothing);
    await tester.tap(find.byType(InfoButton));
    await TestApp.settle(tester);
    expect(find.textContaining('bewertet nichts'), findsOneWidget);
    for (final word in [..._evaluative, 'früher', 'später']) {
      expect(find.textContaining(word), findsNothing, reason: word);
    }
    await app.dispose(tester);
  });
}

/// Wörter, die nach Bewertung, Normalbereich oder Handlungsempfehlung klingen.
const _evaluative = ['auffällig', 'normal', 'Arzt', 'Ärzt', 'abklären', 'Lebererkrankung', 'verspätet'];
