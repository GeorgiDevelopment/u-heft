import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';

part 'vaccinations_dao.g.dart';

/// Eingetragene Impfungen eines Kindes.
@DriftAccessor(tables: [Vaccinations])
class VaccinationsDao extends SyncAccessor with _$VaccinationsDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'vaccination';

  Stream<List<Vaccination>> watchForChild(String childId) =>
      (select(vaccinations)
            ..where((v) => v.childId.equals(childId) & v.deletedAt.isNull())
            ..orderBy([(v) => OrderingTerm.asc(v.date), (v) => OrderingTerm.asc(v.createdAt)]))
          .watch();

  Future<Vaccination?> byId(String id) => (select(vaccinations)..where((v) => v.id.equals(id))).getSingleOrNull();

  /// Neu anlegen ([id] = `null`) oder ändern; [vaccine] ist eine ID aus [Vaccines].
  Future<Vaccination> save({
    required String childId,
    required DateTime date,
    required String vaccine,
    String? id,
    String? productName,
    String? batchNumber,
    String? practiceName,
    String? note,
  }) => transaction(() async {
    if (!Vaccines.byId.containsKey(vaccine)) throw ArgumentError.value(vaccine, 'vaccine', 'kein Standard-Impfstoff');
    final existing = id == null ? null : await byId(id);
    final rowId = existing?.id ?? newId();
    final hlc = clock.next();
    String? text(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    return await upsert(
      vaccinations,
      entity,
      rowId,
      VaccinationsCompanion.insert(
        id: rowId,
        createdAt: existing?.createdAt ?? now(),
        updatedAt: hlc,
        childId: childId,
        date: dateOnly(date),
        vaccine: vaccine,
        productName: Value(text(productName)),
        batchNumber: Value(text(batchNumber)),
        practiceName: Value(text(practiceName)),
        note: Value(text(note)),
      ),
      hlc,
    );
  });

  Future<void> remove(String id) => erase(vaccinations, entity, id);
}
