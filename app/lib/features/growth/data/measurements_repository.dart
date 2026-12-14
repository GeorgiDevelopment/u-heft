import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';

/// Gewicht, Größe und Kopfumfang (Ganzzahlen: Gramm, Millimeter).
class MeasurementsRepository {
  new(this._dao);

  final MeasurementsDao _dao;

  Stream<List<Measurement>> watchForChild(String childId) => _dao.watchForChild(childId);

  /// Neu anlegen ([id] = `null`) oder ändern. [examinationId] hält die Verknüpfung zur Untersuchung.
  Future<Measurement> save({
    required String childId,
    required DateTime date,
    String? id,
    String? examinationId,
    int? weightG,
    int? lengthMm,
    int? headMm,
  }) => _dao.save(
    childId: childId,
    date: date,
    id: id,
    examinationId: examinationId,
    weightG: weightG,
    lengthMm: lengthMm,
    headMm: headMm,
  );

  Future<void> remove(String id) => _dao.remove(id);
}

final measurementsRepositoryProvider = Provider((ref) => MeasurementsRepository(ref.watch(daosProvider).measurements));

final measurementsProvider = StreamProvider.family<List<Measurement>, String>(
  (ref, childId) => ref.watch(measurementsRepositoryProvider).watchForChild(childId),
);
