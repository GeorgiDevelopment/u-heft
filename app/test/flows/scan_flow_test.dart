import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/features/scan/data/platform_recognizer.dart';
import 'package:uheft/features/scan/domain/box_rect.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';

import '../helpers/test_app.dart';

/// 1×1-PNG als Platzhalter für das Foto.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8/5+hHgAHggJ/PchI7wAAAABJRU5ErkJggg==',
);

class _FakeCapture implements DocumentCapture {
  new(this.photo);

  final String photo;

  @override
  bool get cropsPages => false;

  @override
  Future<List<String>> camera() async => [photo];

  @override
  Future<List<String>> gallery() async => [photo];

  @override
  Future<List<String>> lostPhotos() async => const [];
}

class _FakeTools implements PageImageTools {
  @override
  Future<PreparedImage> prepare(String path) async {
    final copy = '$path.prepared.png';
    File(path).copySync(copy);
    return PreparedImage(path: copy, size: const Size(1000, 1400));
  }

  @override
  Future<String> warp(String path, List<Offset> corners) async {
    final copy = '$path.warped.png';
    File(path).copySync(copy);
    return copy;
  }
}

/// Liefert die echte PaddleOCR-Ausgabe einer U4-Ergebnisseite (Fixture).
class _FakeRecognizer implements TextRecognizerService {
  @override
  Future<OcrResult> recognize(String imagePath) async {
    final json = jsonDecode(File('test/fixtures/paddle_u4_photo.json').readAsStringSync()) as List<dynamic>;
    return OcrResult([
      for (final l in json.cast<Map<String, dynamic>>())
        OcrLine(
          l['text'] as String,
          BoxRect.fromLTRB(
            (l['l'] as num).toDouble(),
            (l['t'] as num).toDouble(),
            (l['r'] as num).toDouble(),
            (l['b'] as num).toDouble(),
          ),
        ),
    ]);
  }
}

void main() {
  testWidgets('Heft scannen: Foto → Zuschnitt → erkennen → speichern → Untersuchung', (tester) async {
    final app = await TestApp.create();
    final child = await app.addChild(tester);
    final photo = File('${app.dir.path}/foto.png')..writeAsBytesSync(_png);
    await app.pump(
      tester,
      extra: [
        documentCaptureProvider.overrideWithValue(_FakeCapture(photo.path)),
        pageImageToolsProvider.overrideWithValue(_FakeTools()),
        textRecognizerProvider.overrideWithValue(_FakeRecognizer()),
      ],
    );

    await tester.tap(find.byTooltip('Heft scannen').first);
    await TestApp.settle(tester);
    await tester.tap(find.text('Aus Fotos wählen'));
    await TestApp.settle(tester);
    expect(find.text('Seite zuschneiden'), findsOneWidget);
    await tester.tap(find.text('Übernehmen'));
    await TestApp.settle(tester);

    expect(find.text('1 Seite aufgenommen'), findsOneWidget);
    expect(photo.existsSync(), isFalse, reason: 'Original nach dem Zuschnitt gelöscht');
    await tester.tap(find.text('Fertig – Seite erkennen'));
    await TestApp.settle(tester);

    expect(find.textContaining('Erkannt: U4'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Übernehmen & verschlüsselt speichern'),
      200,
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last,
    );
    await tester.tap(find.text('Übernehmen & verschlüsselt speichern'));
    await TestApp.waitFor(tester, () async => (await app.daos.attachments.watchForChild(child.id).first).isNotEmpty);
    expect(find.textContaining('nicht gespeichert'), findsNothing);

    final exam = await tester.runAsync(() => app.daos.examinations.one(child.id, 'U4'));
    expect(exam?.performedDate, DateTime.utc(2026, 7, 20));
    final m = await tester.runAsync(() => app.daos.measurements.forExamination(exam!.id));
    expect((m?.weightG, m?.lengthMm, m?.headMm), (5890, 600, 410));
    final attachments = await tester.runAsync(() => app.daos.attachments.watchForChild(child.id).first);
    expect(attachments, hasLength(1));
    expect(find.textContaining('U4 · 3.'), findsOneWidget, reason: 'Untersuchung U4 ist geöffnet');
    await app.dispose(tester);
  });
}
