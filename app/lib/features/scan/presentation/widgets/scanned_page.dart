import 'package:flutter/widgets.dart';
import 'package:uheft/domain/measurement/measurement_input.dart';
import 'package:uheft/features/scan/application/scan_import.dart';
import 'package:uheft/features/scan/domain/extractors.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';

/// Eine gescannte Seite mit erkannten und vom Nutzer korrigierten Werten.
class ScannedPage {
  new({
    required this.path,
    required this.ocr,
    required this.type,
    required this.extracted,
    this.examId,
    this.ocrFailed = false,
  }) {
    final x = extracted;
    date = x.date?.value;
    weight.text = x.weightG == null ? '' : '${x.weightG!.value}';
    length.text = x.lengthMm == null ? '' : MeasurementInput.formatCm(x.lengthMm!.value);
    head.text = x.headMm == null ? '' : MeasurementInput.formatCm(x.headMm!.value);
  }

  final String path;
  final OcrResult ocr;
  final PageType type;
  final ExtractedPage extracted;

  /// Die Texterkennung ist abgebrochen (nicht: kein Text gefunden).
  final bool ocrFailed;
  String? examId;
  DateTime? date;
  final weight = TextEditingController();
  final length = TextEditingController();
  final head = TextEditingController();
  bool saved = false;
  bool skipped = false;

  /// Für den Import (Speichern) aufbereitete Werte.
  PageImport toImport() => PageImport(
    imagePath: path,
    pageType: type.key,
    ocrText: ocr.text,
    examId: examId,
    date: date,
    isResultsPage: type.section == PageSection.results,
    weight: weight.text,
    length: length.text,
    head: head.text,
  );

  void dispose() {
    weight.dispose();
    length.dispose();
    head.dispose();
  }
}
