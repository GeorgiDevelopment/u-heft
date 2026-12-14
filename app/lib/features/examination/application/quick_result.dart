import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/age.dart';

/// Ergebnis in einem Schritt: „war da“ mit Gesamtergebnis, ohne das ganze
/// Formular. Formularwerte und Körpermaße bleiben unberührt.
class QuickResult {
  const new(this.daos);

  final Daos daos;

  /// [noFindings]: `null` bei Untersuchungen ohne Gesamtergebnis (J1).
  /// Liefert den vorherigen Stand – für „Rückgängig“.
  Future<Examination> call({
    required String childId,
    required ExamDefinition def,
    required DateTime date,
    bool? noFindings,
    String? findingsText,
  }) => daos.transaction(() async {
    final exam = await daos.examinations.ensure(childId, def.id);
    final text = findingsText?.trim();
    await daos.examinations.save(
      exam.copyWith(
        performedDate: Value(dateOnly(date)),
        declined: false,
        noFindings: Value(noFindings ?? exam.noFindings),
        findingsText: (text == null || text.isEmpty) ? Value(exam.findingsText) : Value(text),
      ),
    );
    return exam;
  });

  /// Untersuchung auslassen („Eltern wünschten keine Untersuchung“); ein Termin entfällt.
  /// Liefert den vorherigen Stand – für „Rückgängig“.
  Future<Examination> skip({required String childId, required ExamDefinition def}) => daos.transaction(() async {
    final exam = await daos.examinations.ensure(childId, def.id);
    await daos.examinations.save(
      exam.copyWith(declined: true, plannedDate: const Value(null), plannedTime: const Value(null)),
    );
    return exam;
  });

  /// Eingetragenen Termin entfernen – die Untersuchung bleibt vorgesehen. Liefert den vorherigen Stand – für „Rückgängig“.
  Future<Examination> removeAppointment({required String childId, required ExamDefinition def}) =>
      daos.transaction(() async {
        final exam = await daos.examinations.ensure(childId, def.id);
        await daos.examinations.save(exam.copyWith(plannedDate: const Value(null), plannedTime: const Value(null)));
        return exam;
      });

  /// Ausgelassene Untersuchung doch wieder vorsehen.
  Future<void> resume({required String childId, required ExamDefinition def}) async {
    final exam = await daos.examinations.one(childId, def.id);
    if (exam != null) await daos.examinations.save(exam.copyWith(declined: false));
  }

  /// Stellt den Stand vor [call], [skip] bzw. [removeAppointment] wieder her.
  Future<void> undo(Examination previous) => daos.examinations.save(previous);
}

final quickResultProvider = Provider((ref) => QuickResult(ref.watch(daosProvider)));
