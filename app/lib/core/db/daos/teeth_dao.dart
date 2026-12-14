import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/time/age.dart';

part 'teeth_dao.g.dart';

/// Durchbruch der Milchzähne (FDI-Schema).
@DriftAccessor(tables: [Teeth])
class TeethDao extends SyncAccessor with _$TeethDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'tooth';

  Stream<List<Tooth>> watchForChild(String childId) =>
      (select(teeth)..where((t) => t.childId.equals(childId) & t.deletedAt.isNull())).watch();

  /// Markiert einen Milchzahn als durchgebrochen (oder entfernt die Markierung).
  Future<void> setErupted(String childId, int fdi, DateTime? date) => transaction(() async {
    final existing = await (select(
      teeth,
    )..where((t) => t.childId.equals(childId) & t.fdi.equals(fdi))).getSingleOrNull();
    if (date == null) {
      if (existing != null) await erase(teeth, entity, existing.id);
      return;
    }
    final hlc = clock.next();
    final id = existing?.id ?? naturalId(entity, [childId, fdi]);
    await upsert(
      teeth,
      entity,
      id,
      TeethCompanion.insert(
        id: id,
        createdAt: existing?.createdAt ?? now(),
        updatedAt: hlc,
        childId: childId,
        fdi: fdi,
        eruptedDate: Value(dateOnly(date)),
      ),
      hlc,
    );
  });
}
