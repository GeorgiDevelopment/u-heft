import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/domain/catalog/catalog_types.dart';
import 'package:uheft/domain/catalog/form_catalog.dart';
import 'package:uheft/features/examination/presentation/widgets/exam_checklist.dart';

void main() {
  testWidgets('Entwicklungsschritte: abgehakt = erreicht, Haken entfernen speichert „nicht erreicht“', (tester) async {
    const id = 'u5.dev.gross_motor.milestone';
    final section = visibleForm('U5').firstWhere((s) => s.kind == SectionKind.development);
    final values = <String, Object?>{};
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: SingleChildScrollView(
              child: ExamChecklist(
                sections: [section],
                values: values,
                onChanged: () {},
                firstDate: DateTime.utc(2026, 3, 15),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Abhaken, was dein Kind schon kann'), findsOneWidget);
    await tester.tap(find.text(section.title));
    await tester.pumpAndSettle();

    final label = section.items.firstWhere((i) => i.id == id).label;
    final tile = find.widgetWithText(CheckboxListTile, label);
    expect(tester.widget<CheckboxListTile>(tile).value, isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(values[id], isTrue);
    expect(tester.widget<CheckboxListTile>(tile).value, isFalse);
    expect(find.text('Noch nicht erreicht'), findsOneWidget);
    expect(find.text('1 noch nicht erreicht'), findsOneWidget);
  });
}
