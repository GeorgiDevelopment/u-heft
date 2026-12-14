import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/features/examination/presentation/exam_detail_screen.dart';
import 'package:uheft/features/overview/presentation/widgets/next_card.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('Karte wischen zeigt den nächsten Termin, alle Karten gleich hoch', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester); // geboren 30.03.2026, heute 04.10.2026 → U5 zuerst
    await app.pump(tester);

    expect(find.text('Steht als Nächstes an').hitTestable(), findsOneWidget);
    expect(find.text('Danach').hitTestable(), findsNothing);
    final height = tester.getSize(find.byType(PageView)).height;

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Danach').hitTestable(), findsOneWidget);
    expect(find.text('Steht als Nächstes an').hitTestable(), findsNothing);
    expect(tester.getSize(find.byType(PageView)).height, height);
    await app.dispose(tester);
  });

  testWidgets('„Weitere Termine“ öffnet die Detailseite statt zur Karte zu blättern', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);

    final tile = find.widgetWithText(AgendaTile, 'U6').first;
    await tester.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.byType(ExamDetailScreen), findsOneWidget);
    await app.dispose(tester);
  });
}
