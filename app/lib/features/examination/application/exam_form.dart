import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/catalog/superseded_items.dart';
import 'package:uheft/domain/measurement/measurement_input.dart';
import 'package:uheft/domain/time/age.dart';

/// Inhalt des Formulars „Untersuchung eintragen“ – ohne Widgets, damit Laden,
/// Prüfen und Speichern testbar sind.
class ExamFormData {
  const new({
    this.performedDate,
    this.declined = false,
    this.practice = '',
    this.noFindings,
    this.findingsText = '',
    this.measuresText = '',
    this.history = '',
    this.development,
    this.vaccinationComplete,
    this.missingVaccinations = '',
    this.vitaminK,
    this.nextVaccination,
    this.remarks = '',
    this.weight = '',
    this.length = '',
    this.head = '',
    this.findings = const {},
  });

  /// Gespeicherten Stand ins Formular übertragen. Ohne Datum wird
  /// [suggestedDate] vorgeschlagen (erreichter Termin, sonst heute, wenn die Untersuchung gerade möglich ist).
  factory fromStored({
    required ExamDefinition def,
    Examination? exam,
    Measurement? measurement,
    Map<String, Object?> findings = const {},
    DateTime? suggestedDate,
  }) {
    final m = measurement;
    final adopted = adoptSuperseded(
      findings: findings,
      vitaminK: exam?.vitaminKGiven,
      weight: m?.weightG == null ? '' : MeasurementInput.formatWeight(m!.weightG!, inKg: def.results.weightInKg),
      length: m?.lengthMm == null ? '' : MeasurementInput.formatCm(m!.lengthMm!),
      remarks: exam?.remarks ?? '',
    );
    return ExamFormData(
      performedDate: exam?.performedDate ?? suggestedDate,
      declined: exam?.declined ?? false,
      practice: exam?.practiceName ?? '',
      noFindings: exam?.noFindings,
      findingsText: exam?.findingsText ?? '',
      measuresText: exam?.measuresText ?? '',
      history: exam?.relevantHistory ?? '',
      development: exam?.developmentAgeAppropriate,
      vaccinationComplete: exam?.vaccinationComplete,
      missingVaccinations: exam?.missingVaccinations ?? '',
      vitaminK: adopted.vitaminK,
      nextVaccination: exam?.nextVaccinationDate,
      remarks: adopted.remarks,
      weight: adopted.weight,
      length: adopted.length,
      head: m?.headMm == null ? '' : MeasurementInput.formatCm(m!.headMm!),
      findings: adopted.findings,
    );
  }

  final DateTime? performedDate;
  final bool declined;
  final String practice;
  final bool? noFindings;
  final String findingsText;
  final String measuresText;
  final String history;
  final bool? development;
  final bool? vaccinationComplete;
  final String missingVaccinations;
  final bool? vitaminK;
  final DateTime? nextVaccination;
  final String remarks;
  final String weight;
  final String length;
  final String head;

  /// Werte aus dem Formular-Katalog (Item-ID → Wert).
  final Map<String, Object?> findings;

  MeasurementInput measurements(ExamDefinition def) => MeasurementInput.parse(
    weight: weight,
    length: length,
    head: head,
    unit: def.results.weightInKg ? WeightUnit.kilograms : WeightUnit.grams,
  );

  String? validationError(ExamDefinition def) => measurements(def).validationError(hasDate: performedDate != null);

  /// Formularwerte auf einen Datensatz anwenden (leere Texte werden `null`).
  Examination applyTo(Examination base) {
    String? text(String s) => s.trim().isEmpty ? null : s.trim();
    return base.copyWith(
      performedDate: Value(performedDate),
      declined: declined,
      practiceName: Value(text(practice)),
      noFindings: Value(noFindings),
      findingsText: Value(noFindings == true ? null : text(findingsText)),
      measuresText: Value(text(measuresText)),
      relevantHistory: Value(text(history)),
      developmentAgeAppropriate: Value(development),
      vaccinationComplete: Value(vaccinationComplete),
      missingVaccinations: Value(vaccinationComplete == true ? null : text(missingVaccinations)),
      vitaminKGiven: Value(vitaminK),
      nextVaccinationDate: Value(nextVaccination),
      remarks: Value(text(remarks)),
    );
  }
}

/// Gespeicherter Stand einer Untersuchung für das Formular.
typedef StoredExam = ({Examination? exam, Measurement? measurement, ExamFormData form});

class LoadExamForm {
  const new(this.daos);

  final Daos daos;

  Future<StoredExam> call({
    required String childId,
    required ExamDefinition def,
    required DateTime today,
    DateRange? tolerance,
  }) async {
    final exam = await daos.examinations.one(childId, def.id);
    final findings = exam == null ? const <String, Object?>{} : await daos.examinations.findingsOf(exam.id);
    final measurement = exam == null ? null : await daos.measurements.forExamination(exam.id);
    final planned = exam?.plannedDate;
    return (
      exam: exam,
      measurement: measurement,
      form: ExamFormData.fromStored(
        def: def,
        exam: exam,
        measurement: measurement,
        findings: findings,
        // Ein erreichter Termin ist der wahrscheinlichste Tag. Sonst nur vorschlagen, wenn die Untersuchung
        // gerade möglich ist – bei einer längst vergangenen U wäre „heute“ sicher falsch.
        suggestedDate: planned != null && !planned.isAfter(today)
            ? planned
            : (tolerance?.contains(today) ?? false)
            ? dateOnly(today)
            : null,
      ),
    );
  }
}

/// Speichert Untersuchung, Formularwerte und Körpermaße in **einer**
/// Transaktion – bricht etwas ab, bleibt der alte Stand vollständig erhalten.
class SaveExamination {
  const new(this.daos);

  final Daos daos;

  Future<Examination> call({
    required String childId,
    required ExamDefinition def,
    required ExamFormData form,
    Measurement? measurement,
  }) => daos.transaction(() async {
    final base = await daos.examinations.ensure(childId, def.id);
    final saved = await daos.examinations.save(form.applyTo(base));
    await daos.examinations.applyFindings(saved.id, form.findings);
    final m = form.measurements(def);
    if (!m.isEmpty) {
      await daos.measurements.save(
        id: measurement?.id,
        childId: childId,
        examinationId: saved.id,
        date: form.performedDate!,
        weightG: m.weightG,
        lengthMm: m.lengthMm,
        headMm: m.headMm,
      );
    } else if (measurement != null) {
      await daos.measurements.remove(measurement.id);
    }
    return saved;
  });
}

final loadExamFormProvider = Provider((ref) => LoadExamForm(ref.watch(daosProvider)));
final saveExaminationProvider = Provider((ref) => SaveExamination(ref.watch(daosProvider)));
