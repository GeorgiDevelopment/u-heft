import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';

import '../helpers/test_app.dart';

/// Große Schrift (200 %) auf einem normalen Smartphone: kein Bildschirm darf
/// überlaufen (RenderFlex overflow o. ä.).
void main() {
  final screens = <String>[
    Routes.overview,
    Routes.exams,
    Routes.growth,
    Routes.more,
    Routes.exam('U4', tab: 0),
    Routes.exam('U5'),
    Routes.exam('J1'),
    Routes.examEdit('U5'),
    Routes.vaccinations,
    Routes.vaccinationNew(),
    Routes.settings,
    Routes.backupCode(),
    Routes.restore,
    Routes.card,
    Routes.stool,
    Routes.teeth,
    Routes.notes(),
  ];

  for (final route in screens) {
    testWidgets('200 % Schrift: $route', (tester) async {
      final app = await TestApp.create();
      final child = await app.addChild(tester);
      await tester.runAsync(() async {
        final u4 = await app.daos.examinations.ensure(child.id, 'U4');
        await app.daos.examinations.save(
          u4.copyWith(performedDate: Value(DateTime.utc(2026, 7, 20)), noFindings: const Value(true)),
        );
      });
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      try {
        await app.pump(tester, size: const Size(1080, 2340), textScale: 2);
        unawaited(GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route));
        await TestApp.settle(tester);
        // Auch der untere Teil langer Seiten.
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.drag(scrollable.first, const Offset(0, -2000), warnIfMissed: false);
          await TestApp.settle(tester);
        }
      } finally {
        FlutterError.onError = previous;
      }
      await app.dispose(tester);
      expect(errors.map(_describe), isEmpty, reason: route);
    });
  }
}

/// Fehler mit dem betroffenen Widget, damit ein Überlauf schnell zu finden ist.
String _describe(FlutterErrorDetails details) {
  final info = <String>[];
  details.informationCollector?.call().forEach((node) => info.add(node.toStringDeep()));
  final where = info.join('\n').split('\n').where((l) => l.contains('file://')).take(3);
  return [details.exceptionAsString(), ...where].join('\n');
}
