import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/main.dart';

import '../helpers/test_app.dart';

// Keine Perzentilkurven, solange keine passend lizenzierte Referenz vorliegt.
void main() {
  testWidgets('Wachstum zeigt den Verlauf ohne Perzentilkurven', (tester) async {
    final app = await TestApp.create();
    await app.addChild(tester);
    await app.pump(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.growth);
    await TestApp.settle(tester);
    // Erklärung hinter dem (i).
    await tester.tap(find.byTooltip('Info: Wachstumskurve'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Verlauf eurer Messwerte'), findsOneWidget);
    expect(find.textContaining('WHO'), findsNothing);
    await app.dispose(tester);
  });

  test('Open-Source-Lizenzen ohne WHO-Daten', () async {
    registerNativeLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    expect(entries.where((e) => e.packages.any((p) => p.contains('WHO'))), isEmpty);
  });
}
