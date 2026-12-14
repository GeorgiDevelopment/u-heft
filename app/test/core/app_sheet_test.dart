import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/widgets/app_sheet.dart';

void main() {
  /// Öffnet ein Sheet mit [rows] Zeilen in einem Handy-Fenster (390 × 844 Punkte); [closed] meldet das Schließen.
  Future<ValueNotifier<bool>> open(WidgetTester tester, {required int rows}) async {
    tester.view
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final closed = ValueNotifier(false);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                await showAppSheet<void>(
                  context,
                  builder: (_) => AppSheetBody(
                    header: const Text('Kopf'),
                    child: Column(
                      children: [for (var i = 0; i < rows; i++) SizedBox(height: 60, child: Text('Zeile $i'))],
                    ),
                  ),
                );
                closed.value = true;
              },
              child: const Text('öffnen'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    return closed;
  }

  testWidgets('Wenig Inhalt: nur so hoch wie nötig, wegwischen geht auch aus dem Inhalt', (tester) async {
    final closed = await open(tester, rows: 2);
    expect(tester.getSize(find.byType(BottomSheet)).height, lessThan(300));
    await tester.drag(find.text('Zeile 1'), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(closed.value, isTrue);
  });

  testWidgets('Viel Inhalt: bleibt unter der Höchstgrenze, scrollt, und der Kopf schließt das Sheet', (tester) async {
    final closed = await open(tester, rows: 40);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(BottomSheet)).height, lessThanOrEqualTo(844 * appSheetMaxHeightFactor));

    final row = tester.getTopLeft(find.text('Zeile 3')).dy;
    final head = tester.getTopLeft(find.text('Kopf')).dy;
    await tester.drag(find.text('Zeile 3'), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Zeile 3')).dy, lessThan(row), reason: 'der Inhalt scrollt');
    expect(tester.getTopLeft(find.text('Kopf')).dy, head, reason: 'der Kopf bleibt stehen');

    await tester.drag(find.text('Kopf'), const Offset(0, 700));
    await tester.pumpAndSettle();
    expect(closed.value, isTrue);
  });
}
