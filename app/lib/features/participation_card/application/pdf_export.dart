import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/domain/catalog/catalog_types.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/catalog/form_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

const _yellow = PdfColor.fromInt(0xFFF2C230);

pw.Widget _footer(pw.Context context) => pw.Container(
  alignment: pw.Alignment.centerRight,
  margin: const pw.EdgeInsets.only(top: 12),
  child: pw.Text(
    '${Brand.exportFooter} · Seite ${context.pageNumber}/${context.pagesCount}',
    style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
  ),
);

String _childName(Child c) => [c.firstName, c.lastName].where((s) => s.isNotEmpty).join(' ');

/// Teilnahmenachweis ohne Befunde – wie die herausnehmbare Karte im Heft.
Future<Uint8List> buildParticipationCard({
  required Child child,
  required List<ScheduleEntry> schedule,
  required bool includeDental,
  // Nur auf ausdrücklichen Wunsch (Einstellung „Masernschutz auf der Teilnahmekarte“).
  List<DateTime> measlesDates = const [],
}) async {
  final doc = pw.Document(title: 'Teilnahmekarte ${child.firstName}', author: Brand.appName, creator: Brand.appName);
  final rows = schedule
      .where(
        (e) =>
            e.definition.kind == ExamKind.pediatric && e.definition.id != 'U1' ||
            includeDental && e.definition.kind == ExamKind.dental,
      )
      .toList();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(28),
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            color: _yellow,
            width: double.infinity,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('Teilnahmekarte', style: const pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.Text(
                  'Früherkennungsuntersuchungen – Selbstauskunft der Eltern',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 14),
          pw.Text('Name: ${_childName(child)}', style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Geburtstag: ${formatDate(child.birthDate)}', style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 14),
          pw.TableHelper.fromTextArray(
            headers: ['Untersuchung', 'Zeitraum', 'Wahrgenommen am'],
            headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            data: [
              for (final e in rows)
                [
                  e.definition.title,
                  e.definition.periodLabel,
                  if (e.progress.performedDate == null) '–' else formatDate(e.progress.performedDate!),
                ],
            ],
          ),
          if (measlesDates.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text('Masernschutz', style: const pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
            pw.Text(
              [for (final (i, d) in measlesDates.indexed) '${i + 1}. Impfung am ${formatDate(d)}'].join(' · '),
              style: const pw.TextStyle(fontSize: 9),
            ),
            pw.Text(
              VaccinationTexts.measlesCardNote,
              style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700),
            ),
          ],
          pw.Spacer(),
          pw.Text(
            'Diese Übersicht enthält bewusst keine Untersuchungsergebnisse. Sie wurde von den Eltern '
            'mit der App erstellt und ersetzt nicht die abgestempelte Teilnahmekarte aus dem gelben Heft.',
            style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700),
          ),
          _footer(context),
        ],
      ),
    ),
  );
  return await doc.save();
}

/// Zusammenfassung aller eingetragenen Ergebnisse – nur für die Familie.
Future<Uint8List> buildHeftSummary({
  required Child child,
  required List<ScheduleEntry> schedule,
  required Map<String, Examination> exams,
  required Map<String, Map<String, Object?>> findings,
  required List<Measurement> measurements,
  List<Vaccination> vaccinations = const [],
}) async {
  final doc = pw.Document(title: 'U-Heft ${child.firstName}', author: Brand.appName, creator: Brand.appName);
  final done = schedule.where((e) => exams[e.definition.id]?.performedDate != null).toList();
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      footer: _footer,
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          color: _yellow,
          width: double.infinity,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Kinderuntersuchungsheft – Zusammenfassung',
                style: const pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
              ),
              pw.Text('${_childName(child)} · geboren am ${formatDate(child.birthDate)}'),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Vertraulich – enthält Gesundheitsdaten. Keine Institution darf Einsicht verlangen.',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.red800),
        ),
        pw.SizedBox(height: 12),
        if (done.isEmpty) pw.Text('Noch keine Untersuchungen eingetragen.'),
        for (final e in done)
          ..._examBlock(
            e.definition,
            exams[e.definition.id]!,
            findings[exams[e.definition.id]!.id] ?? const {},
            measurements,
          ),
        if (vaccinations.isNotEmpty) ...[
          pw.Header(text: 'Impfungen (selbst eingetragen)'),
          pw.TableHelper.fromTextArray(
            headers: ['Datum', 'Impfung', 'Handelsname', 'Charge', 'Praxis'],
            headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            data: [
              for (final v in vaccinations)
                [
                  formatDate(v.date),
                  v.standardVaccine.name,
                  v.productName ?? '',
                  v.batchNumber ?? '',
                  v.practiceName ?? '',
                ],
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            '$vaccinationSource. ${VaccinationTexts.disclaimer}',
            style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey700),
          ),
        ],
      ],
    ),
  );
  return await doc.save();
}

List<pw.Widget> _examBlock(ExamDefinition def, Examination exam, Map<String, Object?> values, List<Measurement> all) {
  final m = all.where((x) => x.examinationId == exam.id).firstOrNull;
  final marked = <String>[
    for (final s in visibleForm(def.id))
      for (final i in s.items)
        if (values.containsKey(i.id))
          if (values[i.id] is bool && i.kind == ItemKind.milestoneNotMet)
            'Noch nicht erreicht: ${i.label}'
          else if (values[i.id] is bool)
            i.label
          else
            '${i.label}: ${values[i.id]}${i.unit == null ? '' : ' ${i.unit}'}',
  ];
  final overall = switch (exam.noFindings) {
    true => 'Keine Auffälligkeiten',
    false => 'Auffälligkeiten zur Beobachtung${(exam.findingsText ?? '').isEmpty ? '' : ': ${exam.findingsText}'}',
    null => null,
  };
  return [
    pw.Header(text: '${def.title} · ${def.periodLabel}'),
    pw.Text(
      'Durchgeführt am ${formatDate(exam.performedDate!)}${exam.practiceName == null ? '' : ' · ${exam.practiceName}'}',
    ),
    if (overall != null) pw.Text('Gesamtergebnis: $overall'),
    if ((exam.measuresText ?? '').isNotEmpty) pw.Text('Maßnahmen: ${exam.measuresText}'),
    if (m != null)
      pw.Text(
        [
          if (m.weightG != null) 'Gewicht ${formatWeightG(m.weightG!)}',
          if (m.lengthMm != null) 'Größe ${formatCm(m.lengthMm!)}',
          if (m.headMm != null) 'Kopfumfang ${formatCm(m.headMm!)}',
        ].join(' · '),
      ),
    if (marked.isNotEmpty) ...[
      pw.SizedBox(height: 4),
      pw.Text('Angekreuzt:', style: const pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      for (final x in marked) pw.Bullet(text: x, style: const pw.TextStyle(fontSize: 9)),
    ],
    if ((exam.remarks ?? '').isNotEmpty) pw.Text('Bemerkungen: ${exam.remarks}'),
    pw.SizedBox(height: 10),
  ];
}
