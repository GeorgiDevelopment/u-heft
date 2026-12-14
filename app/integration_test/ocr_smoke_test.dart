// Prüft die nativen Teile auch im Release-Build (R8, Keep-Regeln, JNI):
// - Texterkennung: zeichnet eine kleine Heftseite, lässt sie aufbereiten, entzerren und erkennen
// - Erinnerungen: plant eine Benachrichtigung (Serialisierung im Plugin) und entfernt sie wieder
// - Ordner für Sicherungen: Kanal antwortet (ohne gewählten Ordner)
//
//   app/tool/ocr_bench.sh release
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/notifications/local_notification_scheduler.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/features/scan/data/platform_recognizer.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';

Future<String> _renderPage() async {
  const size = Size(1200, 1600);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    // Dunkler Tisch, gelbe Seite – wie ein Foto.
    ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF3B3530))
    ..drawRect(const Rect.fromLTWH(100, 120, 1000, 1360), Paint()..color = const Color(0xFFF6DC6E));
  void text(String s, double x, double y, double fontSize) {
    TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(color: Colors.black, fontSize: fontSize),
        ),
        textDirection: TextDirection.ltr,
      )
      ..layout()
      ..paint(canvas, Offset(x, y));
  }

  text('U4', 160, 170, 56);
  text('3.- 4. Lebensmonat', 320, 185, 36);
  text('Ergebnisse', 160, 320, 64);
  text('Körpermaße:', 160, 470, 30);
  text('Körpergewicht in g', 420, 470, 30);
  text('6120', 460, 530, 44);
  final image = await recorder.endRecording().toImage(size.width.toInt(), size.height.toInt());
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(p.join((await getTemporaryDirectory()).path, 'ocr_smoke.png'));
  await file.writeAsBytes(png!.buffer.asUint8List());
  return file.path;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Texterkennung läuft nativ durch', (tester) async {
    final result = await tester.runAsync(() async {
      final path = await _renderPage();
      const tools = PageImageTools();
      final prepared = await tools.prepare(path);
      expect(prepared.corners, isNotNull, reason: 'Seite auf dem Tisch sollte gefunden werden');
      final warped = await tools.warp(prepared.path, prepared.corners!);
      return await const PlatformTextRecognizer().recognize(warped);
    });
    final type = const PageClassifier().classify(result!);
    expect(result.text.toLowerCase(), contains('ergebnisse'));
    expect(type.examId, 'U4');
  });

  testWidgets('Erinnerung lässt sich planen und entfernen', (tester) async {
    final pending = await tester.runAsync(() async {
      final scheduler = LocalNotificationScheduler();
      await scheduler.initialize();
      await scheduler.schedule(
        NoticeRequest(
          id: 4242,
          fireAt: DateTime.now().add(const Duration(days: 30)),
          title: 'Smoke-Test',
          body: 'wird gleich wieder entfernt',
          payload: '{"v":1}',
        ),
      );
      final ids = (await scheduler.pending()).map((n) => n.id).toList();
      await scheduler.cancel(4242);
      return ids;
    });
    expect(pending, contains(4242));
  });

  testWidgets('Ordner-Kanal antwortet', (tester) async {
    final folder = await tester.runAsync(() => const PlatformBackupFolder().current());
    expect(folder, isNull);
  });
}
