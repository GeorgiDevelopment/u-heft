import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/time/age.dart';

part 'stool_dao.g.dart';

/// Beobachtungen zur Stuhlfarbkarte.
@DriftAccessor(tables: [StoolObservations])
class StoolDao extends SyncAccessor with _$StoolDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'stool';

  Stream<List<StoolObservation>> watchForChild(String childId) =>
      (select(stoolObservations)
            ..where((s) => s.childId.equals(childId) & s.deletedAt.isNull())
            // Gleicher Tag: neuester Eintrag zuerst (UUIDv7) – auf allen gekoppelten Handys gleich.
            ..orderBy([(s) => OrderingTerm.desc(s.date), (s) => OrderingTerm.desc(s.id)]))
          .watch();

  Future<StoolObservation> add(String childId, DateTime date, int colorIndex, {String? comment}) {
    if (colorIndex < 1 || colorIndex > 7) throw RangeError.range(colorIndex, 1, 7, 'colorIndex');
    final id = newId();
    final hlc = clock.next();
    return upsert(
      stoolObservations,
      entity,
      id,
      StoolObservationsCompanion.insert(
        id: id,
        createdAt: now(),
        updatedAt: hlc,
        childId: childId,
        date: dateOnly(date),
        colorIndex: colorIndex,
        comment: Value(comment),
      ),
      hlc,
    );
  }

  /// Datum oder Farbe ändern.
  Future<StoolObservation> save(StoolObservation observation) {
    if (observation.colorIndex < 1 || observation.colorIndex > 7) {
      throw RangeError.range(observation.colorIndex, 1, 7, 'colorIndex');
    }
    final hlc = clock.next();
    return upsert(
      stoolObservations,
      entity,
      observation.id,
      observation.copyWith(date: dateOnly(observation.date), updatedAt: hlc),
      hlc,
    );
  }

  Future<void> remove(String id) => erase(stoolObservations, entity, id);
}
