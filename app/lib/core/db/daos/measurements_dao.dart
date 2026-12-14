import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/time/age.dart';

part 'measurements_dao.g.dart';

@DriftAccessor(tables: [Measurements])
class MeasurementsDao extends SyncAccessor with _$MeasurementsDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'measurement';

  Stream<List<Measurement>> watchForChild(String childId) =>
      (select(measurements)
            ..where((m) => m.childId.equals(childId) & m.deletedAt.isNull())
            ..orderBy([(m) => OrderingTerm.asc(m.date)]))
          .watch();

  Future<Measurement?> forExamination(String examinationId) =>
      (select(measurements)
            ..where((m) => m.examinationId.equals(examinationId) & m.deletedAt.isNull())
            ..limit(1))
          .getSingleOrNull();

  Future<Measurement> save({
    required String childId,
    required DateTime date,
    String? id,
    String? examinationId,
    int? weightG,
    int? lengthMm,
    int? headMm,
  }) => transaction(() async {
    final hlc = clock.next();
    final existing = id == null ? null : await (select(measurements)..where((m) => m.id.equals(id))).getSingleOrNull();
    final rowId = existing?.id ?? newId();
    return await upsert(
      measurements,
      entity,
      rowId,
      MeasurementsCompanion.insert(
        id: rowId,
        createdAt: existing?.createdAt ?? now(),
        updatedAt: hlc,
        childId: childId,
        examinationId: Value(examinationId),
        date: dateOnly(date),
        weightG: Value(weightG),
        lengthMm: Value(lengthMm),
        headMm: Value(headMm),
      ),
      hlc,
    );
  });

  Future<void> remove(String id) => erase(measurements, entity, id);
}
