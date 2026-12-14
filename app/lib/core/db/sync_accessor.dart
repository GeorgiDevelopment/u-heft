import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uuid/uuid.dart';

/// Basis aller DAOs mit synchronisierbaren Tabellen: Jede Änderung landet in
/// derselben Transaktion zusätzlich in der Outbox, damit sie später
/// verlustfrei synchronisiert werden kann.
///
/// Datenschutz: Die Outbox hält je Datensatz nur den **letzten** Stand –
/// frühere Werte (z. B. eine korrigierte Notiz) leben dort nicht weiter.
/// Gelöscht wird endgültig ([erase]); in der Outbox bleibt nur ein
/// Löschvermerk ohne Inhalt.
abstract class SyncAccessor extends DatabaseAccessor<AppDatabase> {
  new(super.attachedDatabase, this.clock, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final Hlc clock;
  final Uuid _uuid;

  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  String newId() => _uuid.v7();

  DateTime now() => DateTime.now().toUtc();

  /// Leitet die ID eines Datensatzes aus seinem natürlichen Schlüssel ab (UUIDv5), z. B. Untersuchung
  /// = Kind + `U4`. So legen zwei Geräte unabhängig voneinander denselben Datensatz an.
  String naturalId(String entity, List<Object> key) => _uuid.v5(_naturalNamespace, [entity, ...key].join('|'));

  static const _naturalNamespace = '3b1f6c2e-8d4a-4f7b-9a2c-5e6d7f8a9b0c';

  /// Schreibt [row] (Insert oder Update) und protokolliert den gespeicherten
  /// Stand in der Outbox.
  Future<D> upsert<T extends SyncColumns, D extends DataClass>(
    TableInfo<T, D> table,
    String entity,
    String id,
    Insertable<D> row,
    String hlc,
  ) => transaction(() async {
    // Datenklassen würden `null` beim Upsert weglassen – dann ließe sich
    // ein Feld nie leeren. Daher explizit in ein vollständiges Companion
    // umwandeln (alle generierten Datenklassen haben `toCompanion`).
    final insertable = row is DataClass ? (row as dynamic).toCompanion(false) as Insertable<D> : row;
    final before = await (select(table)..where((t) => t.id.equals(id))).getSingleOrNull();
    final entry = before == null ? null : await outboxEntry(attachedDatabase, entity, id);
    await into(table).insertOnConflictUpdate(insertable);
    final stored = await (select(table)..where((t) => t.id.equals(id))).getSingle();
    final json = stored.toJson();
    await writeOutbox(
      attachedDatabase,
      entity,
      id,
      'upsert',
      json,
      hlc,
      fieldHlc: _unchangedFieldClocks(before?.toJson(), json, entry, hlc),
    );
    return stored;
  });

  /// Felder, die sich nicht geändert haben, behalten ihren bisherigen Zeitstempel.
  static Map<String, String> _unchangedFieldClocks(
    Map<String, dynamic>? before,
    Map<String, dynamic> after,
    OutboxEntry? entry,
    String hlc,
  ) {
    if (before == null || entry == null || entry.op != 'upsert') return const {};
    final previous = decodeFieldHlc(entry);
    return {
      for (final field in after.keys)
        if (!syncMetaFields.contains(field) && before[field] == after[field])
          if (previous[field] ?? entry.hlc case final clock when clock != hlc) field: clock,
    };
  }

  /// Löscht einen Datensatz endgültig. In der Outbox ersetzt ein Löschvermerk
  /// (nur die ID) alle bisherigen Einträge des Datensatzes. Liefert `false`,
  /// wenn es den Datensatz nicht (mehr) gibt.
  Future<bool> erase<T extends SyncColumns, D extends DataClass>(TableInfo<T, D> table, String entity, String id) =>
      transaction(() async {
        final count = await (delete(table)..where((t) => t.id.equals(id))).go();
        if (count == 0) return false;
        await writeOutbox(attachedDatabase, entity, id, 'delete', {'id': id}, clock.next());
        return true;
      });

  /// Löscht alle Datensätze, auf die [filter] passt, endgültig (siehe [erase]).
  /// Liefert die Anzahl.
  Future<int> eraseWhere<T extends SyncColumns, D extends DataClass>(
    TableInfo<T, D> table,
    String entity,
    Expression<bool> Function(T t) filter,
  ) => transaction(() async {
    final idColumn = table.asDslTable.id;
    final query = selectOnly(table)
      ..addColumns([idColumn])
      ..where(filter(table.asDslTable));
    final ids = [for (final row in await query.get()) row.read(idColumn)!];
    for (final id in ids) {
      await erase(table, entity, id);
    }
    return ids.length;
  });
}

/// Felder ohne eigenen Inhalt – beim Zusammenführen nicht verglichen.
const syncMetaFields = {'id', 'updatedAt', 'deletedAt'};

/// Letzter Outbox-Eintrag eines Datensatzes (Stand oder Löschvermerk).
Future<OutboxEntry?> outboxEntry(AppDatabase db, String entity, String id) =>
    (db.select(db.outbox)..where((o) => o.entity.equals(entity) & o.entityId.equals(id))).getSingleOrNull();

/// Zeitstempel je Feld; fehlt ein Feld, gilt `entry.hlc`.
Map<String, String> decodeFieldHlc(OutboxEntry entry) =>
    entry.fieldHlc == null ? const {} : (jsonDecode(entry.fieldHlc!) as Map<String, dynamic>).cast<String, String>();

/// Ersetzt alle Outbox-Einträge eines Datensatzes durch seinen letzten Stand. [synced] ist `true`, wenn der Stand
/// so von einem anderen Handy kam.
Future<void> writeOutbox(
  AppDatabase db,
  String entity,
  String id,
  String op,
  Map<String, dynamic> payload,
  String hlc, {
  Map<String, String> fieldHlc = const {},
  bool synced = false,
}) async {
  await (db.delete(db.outbox)..where((o) => o.entity.equals(entity) & o.entityId.equals(id))).go();
  await db
      .into(db.outbox)
      .insert(
        OutboxCompanion.insert(
          entity: entity,
          entityId: id,
          op: op,
          payload: jsonEncode(payload),
          hlc: hlc,
          fieldHlc: Value(fieldHlc.isEmpty ? null : jsonEncode(fieldHlc)),
          synced: Value(synced),
        ),
      );
}

/// Markiert den Stand mit [hlc] als beim anderen Handy angekommen. Hat sich der Datensatz inzwischen geändert, bleibt
/// der neue Stand offen.
Future<void> markOutboxSynced(AppDatabase db, String entity, String id, String hlc) =>
    (db.update(db.outbox)..where((o) => o.entity.equals(entity) & o.entityId.equals(id) & o.hlc.equals(hlc))).write(
      const OutboxCompanion(synced: Value(true)),
    );
