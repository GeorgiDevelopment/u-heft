import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/domain/time/format.dart';

/// Ausdruck des Wiederherstellungscodes zum Aufbewahren (z. B. beim gelben Heft).
Future<Uint8List> recoveryCodePdf(RecoveryCode code, DateTime createdAt) {
  final doc = pw.Document(title: 'Wiederherstellungscode', author: Brand.appName)
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              '${Brand.appName} – Wiederherstellungscode',
              style: const pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              'Erstellt am ${formatDate(createdAt)}',
              style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 32),
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey600, width: 1.5)),
              child: pw.Text(
                code.display,
                style: pw.TextStyle(font: pw.Font.courierBold(), fontSize: 24, letterSpacing: 1),
              ),
            ),
            pw.SizedBox(height: 32),
            pw.Text(
              'Mit diesem Code lassen sich Sicherungen der App wieder öffnen – auf diesem oder einem neuen Gerät. '
              'Ohne den Code sind die Sicherungen nicht lesbar, auch nicht für den Entwickler der App.',
              style: const pw.TextStyle(fontSize: 12, lineSpacing: 3),
            ),
            pw.SizedBox(height: 12),
            pw.Text(
              'Bewahre dieses Blatt sicher auf, zum Beispiel zusammen mit dem gelben Heft. '
              'Gib den Code nicht weiter.',
              style: const pw.TextStyle(fontSize: 12, lineSpacing: 3),
            ),
          ],
        ),
      ),
    );
  return doc.save();
}
