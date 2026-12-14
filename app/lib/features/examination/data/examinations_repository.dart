import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/domain/time/age.dart';

/// Untersuchungen und ihre Befunde. Speichern eines ganzen Formulars: `SaveExamination`.
class ExaminationsRepository {
  new(this._dao);

  final ExaminationsDao _dao;

  Stream<List<Examination>> watchForChild(String childId) => _dao.watchForChild(childId);

  Stream<Examination?> watchOne(String childId, String examId) => _dao.watchOne(childId, examId);

  Stream<Map<String, Object?>> watchFindings(String examinationId) => _dao.watchFindings(examinationId);

  Future<Map<String, Object?>> findingsOf(String examinationId) => _dao.findingsOf(examinationId);

  /// Termin für die Untersuchung [examId] eintragen ([time] als `HH:mm`).
  Future<Examination> planAppointment(String childId, String examId, DateTime date, {String? time}) =>
      _dao.transaction(() async {
        final exam = await _dao.ensure(childId, examId);
        return await _dao.save(exam.copyWith(plannedDate: Value(dateOnly(date)), plannedTime: Value(time)));
      });

  /// Tag der Untersuchung [examId] setzen oder ändern; eine ausgelassene Untersuchung gilt dann als gemacht.
  Future<Examination> setPerformedDate(String childId, String examId, DateTime date) => _dao.transaction(() async {
    final exam = await _dao.ensure(childId, examId);
    return await _dao.save(exam.copyWith(performedDate: Value(dateOnly(date)), declined: false));
  });
}

final examinationsRepositoryProvider = Provider((ref) => ExaminationsRepository(ref.watch(daosProvider).examinations));

final examinationsProvider = StreamProvider.family<List<Examination>, String>(
  (ref, childId) => ref.watch(examinationsRepositoryProvider).watchForChild(childId),
);

/// Untersuchung eines Kindes: Schlüssel (childId, examId).
final examinationProvider = StreamProvider.autoDispose.family<Examination?, (String, String)>(
  (ref, key) => ref.watch(examinationsRepositoryProvider).watchOne(key.$1, key.$2),
);

final findingsProvider = StreamProvider.autoDispose.family<Map<String, Object?>, String>(
  (ref, examinationId) => ref.watch(examinationsRepositoryProvider).watchFindings(examinationId),
);
