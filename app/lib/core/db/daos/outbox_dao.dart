import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';

part 'outbox_dao.g.dart';

/// Änderungsprotokoll für den späteren Sync.
@DriftAccessor(tables: [Outbox])
class OutboxDao extends DatabaseAccessor<AppDatabase> with _$OutboxDaoMixin {
  new(super.attachedDatabase);

  Future<int> pendingCount() async {
    final count = outbox.seq.count();
    final row =
        await (selectOnly(outbox)
              ..addColumns([count])
              ..where(outbox.synced.equals(false)))
            .getSingle();
    return await row.read(count) ?? 0;
  }

  Future<List<OutboxEntry>> pending() =>
      (select(outbox)
            ..where((o) => o.synced.equals(false))
            ..orderBy([(o) => OrderingTerm.asc(o.seq)]))
          .get();

  /// Siehe [markOutboxSynced].
  Future<void> markSynced(String entity, String id, String hlc) => markOutboxSynced(attachedDatabase, entity, id, hlc);

  /// Neuester HLC-Zeitstempel – damit die Uhr nach einem Neustart oder einer
  /// Wiederherstellung nie hinter bereits geschriebene Änderungen zurückfällt.
  Future<String?> latestHlc() async {
    final latest = outbox.hlc.max();
    final row = await (selectOnly(outbox)..addColumns([latest])).getSingle();
    return row.read(latest);
  }

  /// Fortlaufende Nummer der letzten Änderung (Änderungsmarke für Sicherungen).
  Future<int> maxSeq() async {
    final latest = outbox.seq.max();
    final row = await (selectOnly(outbox)..addColumns([latest])).getSingle();
    return await row.read(latest) ?? 0;
  }
}
