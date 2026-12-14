import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/participation_card/application/pdf_export.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';

/// Sammelt alle Einträge eines Kindes und erstellt daraus die Heft-Zusammenfassung als PDF.
class HeftSummaryExport {
  new(this._exams, this._measurements, this._vaccinations);

  final ExaminationsRepository _exams;
  final MeasurementsRepository _measurements;
  final VaccinationsRepository _vaccinations;

  Future<Uint8List> build({
    required Child child,
    required List<ScheduleEntry> schedule,
    required bool withVaccinations,
  }) async {
    final exams = await _exams.watchForChild(child.id).first;
    return await buildHeftSummary(
      child: child,
      schedule: schedule,
      exams: {for (final e in exams) e.examId: e},
      findings: {for (final e in exams) e.id: await _exams.findingsOf(e.id)},
      measurements: await _measurements.watchForChild(child.id).first,
      vaccinations: withVaccinations ? await _vaccinations.watchForChild(child.id).first : const [],
    );
  }
}

final heftSummaryExportProvider = Provider(
  (ref) => HeftSummaryExport(
    ref.watch(examinationsRepositoryProvider),
    ref.watch(measurementsRepositoryProvider),
    ref.watch(vaccinationsRepositoryProvider),
  ),
);
