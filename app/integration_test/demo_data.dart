import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/features/backup/domain/backup_status.dart';
import 'package:uheft/features/scan/domain/box_rect.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';

/// Erfundene Familie für die Store-Screenshots – keine echten Daten.
abstract final class DemoData {
  /// „Heute“ in den Screenshots.
  static final today = DateTime.utc(2026, 10, 5);

  static Future<void> fill(Daos daos) async {
    final mia = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 2, 10), sex: 'f');
    // Erledigte Untersuchungen mit Körpermaßen (Gewicht g, Länge mm, Kopf mm).
    final results = <String, (DateTime, int?, int?, int?)>{
      'U1': (DateTime.utc(2026, 2, 10), 3420, 510, 350),
      'U2': (DateTime.utc(2026, 2, 14), 3350, 515, 352),
      'U3': (DateTime.utc(2026, 3, 12), 4280, 545, 372),
      'U4': (DateTime.utc(2026, 5, 20), 6120, 610, 400),
      'U5': (DateTime.utc(2026, 8, 18), 7650, 665, 425),
      'S_PULSOXY': (DateTime.utc(2026, 2, 11), null, null, null),
      'S_NBS': (DateTime.utc(2026, 2, 12), null, null, null),
      'S_CF': (DateTime.utc(2026, 2, 12), null, null, null),
      'S_HEARING': (DateTime.utc(2026, 2, 12), null, null, null),
      'S_HIP': (DateTime.utc(2026, 3, 12), null, null, null),
      'Z1': (DateTime.utc(2026, 9, 2), null, null, null),
    };
    for (final MapEntry(key: id, value: (date, weight, length, head)) in results.entries) {
      final exam = await daos.examinations.ensure(mia.id, id);
      await daos.examinations.save(
        exam.copyWith(
          performedDate: Value(date),
          noFindings: Value(id.startsWith('U') ? true : null),
          practiceName: Value(id.startsWith('Z') ? 'Zahnarztpraxis Lindenhof' : 'Kinderarztpraxis am Park'),
          developmentAgeAppropriate: Value(id == 'U4' || id == 'U5' ? true : null),
        ),
      );
      if (weight != null) {
        await daos.measurements.save(
          childId: mia.id,
          date: date,
          examinationId: exam.id,
          weightG: weight,
          lengthMm: length,
          headMm: head,
        );
      }
    }
    final u6 = await daos.examinations.ensure(mia.id, 'U6');
    await daos.examinations.save(
      u6.copyWith(plannedDate: Value(DateTime.utc(2026, 12, 14)), plannedTime: const Value('10:30')),
    );

    const visit = [Vaccines.sixInOne, Vaccines.pneumo, Vaccines.rota, Vaccines.menb];
    final vaccinations = [
      for (final v in visit) (DateTime.utc(2026, 4, 14), v),
      for (final v in visit) (DateTime.utc(2026, 6, 16), v),
      (DateTime.utc(2026, 9, 29), Vaccines.rsv),
    ];
    for (final (date, vaccine) in vaccinations) {
      await daos.vaccinations.save(
        childId: mia.id,
        date: date,
        vaccine: vaccine.id,
        practiceName: 'Kinderarztpraxis am Park',
      );
    }
    await daos.settings.write(AppSettings.notifications.key, '1');
    await daos.settings.write(
      AppSettings.backupStatus.key,
      BackupStatus(lastAt: DateTime(2026, 10, 5, 8, 12), marker: 'demo').encode(),
    );
  }

  /// OCR-Ergebnis einer U4-Ergebnisseite (Positionen wie in
  /// `test/fixtures/paddle_u4_photo.json`, Texte korrigiert) – zum Zeichnen und
  /// als Antwort der Fake-Texterkennung.
  static const _page = Size(900, 1260);
  static const _lines = <(String, double, double, double, double, bool)>[
    ('U4', 125, 28, 196, 82, false),
    ('3.–4. Lebensmonat', 230, 40, 470, 76, false),
    ('Ergebnisse', 640, 40, 800, 76, false),
    ('Orientierende Beurteilung der Entwicklung altersgemäß:', 60, 150, 640, 180, false),
    ('ja', 700, 150, 740, 180, true),
    ('Körpermaße:', 60, 230, 220, 260, false),
    ('Körpergewicht in g', 60, 280, 300, 310, false),
    ('Körperlänge in cm', 340, 280, 560, 310, false),
    ('Kopfumfang in cm', 600, 280, 820, 310, false),
    ('6120', 100, 330, 220, 380, true),
    ('61', 400, 330, 470, 380, true),
    ('40', 660, 330, 730, 380, true),
    ('Gesamtergebnis:', 60, 450, 280, 480, false),
    ('keine Auffälligkeiten', 100, 500, 400, 530, false),
    ('Auffälligkeiten zur Beobachtung', 100, 550, 520, 580, false),
    ('Impfstatus beim Verlassen der Praxis vollständig:', 60, 680, 640, 710, false),
    ('ja', 700, 680, 740, 710, true),
    ('nächster Impftermin am:', 60, 820, 360, 850, false),
    ('U5 am:', 60, 900, 200, 930, false),
    ('Unterschrift und Datum:', 480, 1100, 780, 1130, false),
    ('20.05.2026', 520, 1150, 760, 1200, true),
  ];

  static OcrResult get u4Ocr =>
      OcrResult([for (final (text, l, t, r, b, _) in _lines) OcrLine(text, BoxRect.fromLTRB(l, t, r, b))]);

  /// Zeichnet die Heftseite als Foto (gelbliches Papier, Einträge „handschriftlich“ in Blau).
  static Future<File> renderU4Page(Directory dir) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawRect(Offset.zero & _page, Paint()..color = const Color(0xFFFFF8E1));
    final border = Paint()
      ..color = const Color(0xFFB0A060)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas
      ..drawRect(const Rect.fromLTWH(40, 120, 820, 820), border)
      ..drawRect(const Rect.fromLTWH(40, 1080, 820, 140), border);
    for (final (text, l, t, r, b, handwritten) in _lines) {
      TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: handwritten ? const Color(0xFF1F3FA8) : const Color(0xFF3A3A3A),
              fontSize: (b - t) * (handwritten ? 0.85 : 0.7),
              fontStyle: handwritten ? FontStyle.italic : FontStyle.normal,
              fontWeight: text == 'U4' ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )
        ..layout(maxWidth: r - l + 200)
        ..paint(canvas, Offset(l, t));
    }
    // Kreuz bei „keine Auffälligkeiten“.
    final cross = Paint()
      ..color = const Color(0xFF1F3FA8)
      ..strokeWidth = 4;
    canvas
      ..drawLine(const Offset(66, 502), const Offset(90, 528), cross)
      ..drawLine(const Offset(90, 502), const Offset(66, 528), cross);
    final image = await recorder.endRecording().toImage(_page.width.toInt(), _page.height.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('${dir.path}/u4_foto.png');
    await file.writeAsBytes(Uint8List.sublistView(bytes!));
    return file;
  }
}
