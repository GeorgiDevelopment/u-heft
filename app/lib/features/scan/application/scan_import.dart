import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/measurement/measurement_input.dart';
import 'package:uuid/uuid.dart';

/// Eine geprüfte Heftseite, wie sie gespeichert werden soll.
class PageImport {
  const new({
    required this.imagePath,
    required this.pageType,
    required this.ocrText,
    this.examId,
    this.date,
    this.isResultsPage = false,
    this.weight = '',
    this.length = '',
    this.head = '',
  });

  /// Unverschlüsseltes Zwischenbild (wird nach dem Speichern gelöscht).
  final String imagePath;
  final String pageType;
  final String ocrText;
  final String? examId;
  final DateTime? date;

  /// Körpermaße stehen nur auf der Ergebnisseite.
  final bool isResultsPage;
  final String weight;
  final String length;
  final String head;
}

/// Speichert gescannte Seiten: Bild verschlüsselt ablegen, dann Untersuchung,
/// Datum, Körpermaße und Anhang in **einer** Transaktion schreiben, zuletzt das
/// unverschlüsselte Zwischenbild löschen. Schlägt die Transaktion fehl, wird
/// auch die verschlüsselte Datei wieder entfernt.
class ScanImportService {
  new(this.daos, this.files, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Daos daos;
  final FileCrypto files;
  final Uuid _uuid;

  Future<void> storePage({required String childId, required PageImport page, required DateTime today}) async {
    final plain = File(page.imagePath);
    final stored = await files.store(await plain.readAsBytes(), '${_uuid.v7()}.uhf');
    try {
      await daos.transaction(() async {
        Examination? exam;
        if (page.examId != null) {
          exam = await daos.examinations.ensure(childId, page.examId!);
          // Bei mehreren Seiten zählt das Datum der ersten Seite.
          if (page.date != null && exam.performedDate == null) {
            exam = await daos.examinations.save(exam.copyWith(performedDate: Value(page.date), source: 'scan'));
          }
        }
        final def = page.examId == null ? null : examById[page.examId];
        final m = page.isResultsPage
            ? MeasurementInput.parse(
                weight: page.weight,
                length: page.length,
                head: page.head,
                unit: (def?.results.weightInKg ?? false) ? WeightUnit.auto : WeightUnit.grams,
              )
            : const MeasurementInput();
        if (exam != null && !m.isEmpty) {
          final existing = await daos.measurements.forExamination(exam.id);
          await daos.measurements.save(
            id: existing?.id,
            childId: childId,
            examinationId: exam.id,
            date: page.date ?? exam.performedDate ?? today,
            weightG: m.weightG ?? existing?.weightG,
            lengthMm: m.lengthMm ?? existing?.lengthMm,
            headMm: m.headMm ?? existing?.headMm,
          );
        }
        await daos.attachments.add(
          childId: childId,
          examinationId: exam?.id,
          fileName: stored.fileName,
          sha256: stored.sha256,
          pageType: page.pageType,
          ocrText: page.ocrText,
        );
      });
    } on Object {
      await files.delete(stored.fileName);
      rethrow;
    }
    if (plain.existsSync()) await plain.delete();
  }
}

final scanImportProvider = Provider((ref) => ScanImportService(ref.watch(daosProvider), ref.watch(fileCryptoProvider)));
