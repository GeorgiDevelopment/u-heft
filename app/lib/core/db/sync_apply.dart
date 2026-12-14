import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';
import 'package:uheft/core/db/daos/attachments_dao.dart';
import 'package:uheft/core/db/daos/children_dao.dart';
import 'package:uheft/core/db/daos/examinations_dao.dart';
import 'package:uheft/core/db/daos/measurements_dao.dart';
import 'package:uheft/core/db/daos/notes_dao.dart';
import 'package:uheft/core/db/daos/settings_dao.dart';
import 'package:uheft/core/db/daos/stool_dao.dart';
import 'package:uheft/core/db/daos/teeth_dao.dart';
import 'package:uheft/core/db/daos/vaccination_appointments_dao.dart';
import 'package:uheft/core/db/daos/vaccinations_dao.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/core/security/file_crypto.dart';

/// Eine Änderung, wie Geräte sie austauschen: letzter Stand eines Datensatzes oder Löschvermerk (dann ohne
/// Inhalt). Klartext – verschlüsselt wird erst beim Übertragen.
@immutable
class SyncChange {
  const new({
    required this.entity,
    required this.id,
    required this.op,
    required this.hlc,
    this.row = const {},
    this.fieldHlc = const {},
  });

  factory fromEntry(OutboxEntry entry) => SyncChange(
    entity: entry.entity,
    id: entry.entityId,
    op: entry.op,
    hlc: entry.hlc,
    row: entry.op == 'upsert' ? jsonDecode(entry.payload) as Map<String, dynamic> : const {},
    fieldHlc: decodeFieldHlc(entry),
  );

  factory fromJson(Map<String, dynamic> json) => SyncChange(
    entity: json['entity'] as String,
    id: json['id'] as String,
    op: json['op'] as String,
    hlc: json['hlc'] as String,
    row: (json['row'] as Map<String, dynamic>?) ?? const {},
    fieldHlc: (json['fieldHlc'] as Map<String, dynamic>?)?.cast<String, String>() ?? const {},
  );

  final String entity;
  final String id;

  /// `upsert` oder `delete`
  final String op;
  final String hlc;
  final Map<String, dynamic> row;
  final Map<String, String> fieldHlc;

  bool get deleted => op == 'delete';

  Map<String, dynamic> toJson() => {
    'entity': entity,
    'id': id,
    'op': op,
    'hlc': hlc,
    if (!deleted) 'row': row,
    if (fieldHlc.isNotEmpty) 'fieldHlc': fieldHlc,
  };
}

@immutable
class SyncApplyResult {
  const new({required this.applied, required this.scansToDelete});

  /// Anzahl der Änderungen, die hier etwas verändert haben.
  final int applied;

  /// Scan-Dateien gelöschter Anhänge – löscht der Aufrufer nach der Transaktion.
  final List<String> scansToDelete;
}

/// Tabelle eines Datensatztyps mit allem, was das Zusammenführen über sie wissen muss.
class _Kind {
  const new(this.table, this.fromJson, {this.parents = const {}, this.natural = false, this.duplicateOf});

  final TableInfo<SyncColumns, DataClass> table;
  final DataClass Function(Map<String, dynamic> json) fromJson;

  /// Verweise auf andere Datensätze: Feld → Typ. Fehlt der Datensatz, wird die Änderung verworfen.
  final Map<String, String> parents;

  /// ID aus dem natürlichen Schlüssel (`SyncAccessor.naturalId`): Ein gelöschter Datensatz kann mit derselben ID
  /// wieder entstehen, deshalb gilt zwischen Löschen und Ändern der neuere Zeitstempel.
  final bool natural;

  /// Vorhandener Datensatz mit demselben natürlichen Schlüssel, aber anderer ID (Altbestand vor v5).
  final Future<String?> Function(Map<String, dynamic> row, String id)? duplicateOf;
}

/// Führt Änderungen anderer Geräte in die lokale Datenbank zusammen:
/// - Last-Writer-Wins **pro Feld** nach HLC (Feld-Zeitstempel aus der Outbox),
/// - Löschen gewinnt – außer bei IDs aus natürlichen Schlüsseln, dort der neuere Zeitstempel,
/// - idempotent: Eine schon bekannte Änderung ändert nichts.
///
/// Übernommene Stände landen als `synced` in der Outbox (weitergereicht an weitere Handys werden sie trotzdem);
/// hat ein lokales Feld gewonnen, entsteht ein neuer Stand, der zurück an das andere Handy geht.
class SyncApply extends SyncAccessor {
  new(super.attachedDatabase, super.clock, this._children);

  final ChildrenDao _children;

  /// In Abhängigkeitsreihenfolge: erst was andere referenzieren.
  late final Map<String, _Kind> _kinds = () {
    final db = attachedDatabase;
    const child = {'childId': ChildrenDao.entity};
    const childAndExam = {'childId': ChildrenDao.entity, 'examinationId': ExaminationsDao.entity};
    return <String, _Kind>{
      ChildrenDao.entity: _Kind(db.children, Child.fromJson),
      ExaminationsDao.entity: _Kind(db.examinations, Examination.fromJson, parents: child, natural: true),
      ExaminationsDao.findingEntity: _Kind(
        db.findings,
        Finding.fromJson,
        parents: {'examinationId': ExaminationsDao.entity},
        natural: true,
        duplicateOf: (row, id) => _duplicate(
          db.findings,
          (f) => f.examinationId.equals(row['examinationId'] as String) & f.itemId.equals(row['itemId'] as String),
          id,
        ),
      ),
      MeasurementsDao.entity: _Kind(db.measurements, Measurement.fromJson, parents: childAndExam),
      AttachmentsDao.entity: _Kind(db.attachments, Attachment.fromJson, parents: childAndExam),
      NotesDao.entity: _Kind(db.notes, Note.fromJson, parents: child),
      StoolDao.entity: _Kind(db.stoolObservations, StoolObservation.fromJson, parents: child),
      TeethDao.entity: _Kind(
        db.teeth,
        Tooth.fromJson,
        parents: child,
        natural: true,
        duplicateOf: (row, id) => _duplicate(
          db.teeth,
          (t) => t.childId.equals(row['childId'] as String) & t.fdi.equals(row['fdi'] as int),
          id,
        ),
      ),
      VaccinationsDao.entity: _Kind(db.vaccinations, Vaccination.fromJson, parents: child),
      VaccinationAppointmentsDao.entity: _Kind(
        db.vaccinationAppointments,
        VaccinationAppointment.fromJson,
        parents: child,
      ),
    };
  }();

  /// Tabellen, die der Abgleich überträgt – der Test vergleicht sie mit dem Schema.
  @visibleForTesting
  Set<String> get syncedTables => {for (final kind in _kinds.values) kind.table.actualTableName};

  /// Wendet [changes] in einer Transaktion an. Unbekannte Typen (neuere App-Version) werden übersprungen.
  Future<SyncApplyResult> apply(List<SyncChange> changes) => transaction(() async {
    for (final change in changes) {
      clock.receive(change.hlc);
    }
    final order = [..._kinds.keys, SettingsDao.entity];
    int rank(SyncChange c) => order.indexOf(c.entity);
    final known = changes.where((c) => rank(c) >= 0);
    final upserts = known.where((c) => !c.deleted).toList()..sort((a, b) => rank(a) - rank(b));
    // Kinder zuerst (sie löschen alles Abhängige mit), danach von den Blättern aufwärts.
    final deletes = known.where((c) => c.deleted).toList()
      ..sort((a, b) {
        if (a.entity == ChildrenDao.entity || b.entity == ChildrenDao.entity) {
          return (a.entity == ChildrenDao.entity ? 0 : 1) - (b.entity == ChildrenDao.entity ? 0 : 1);
        }
        return rank(b) - rank(a);
      });
    final scans = <String>[];
    var applied = 0;
    for (final change in upserts) {
      final done = change.entity == SettingsDao.entity
          ? await _upsertSetting(change)
          : await _upsert(_kinds[change.entity]!, change);
      if (done) applied++;
    }
    for (final change in deletes) {
      final done = change.entity == SettingsDao.entity
          ? await _deleteSetting(change)
          : await _delete(_kinds[change.entity]!, change, scans);
      if (done) applied++;
    }
    return SyncApplyResult(applied: applied, scansToDelete: scans);
  });

  /// Legt für Datensätze ohne Outbox-Eintrag einen an (Altbestand), damit der erste Abgleich alles überträgt.
  Future<int> backfill() => transaction(() async {
    final db = attachedDatabase;
    final known = <String, Set<String>>{};
    for (final entry in await select(db.outbox).get()) {
      (known[entry.entity] ??= {}).add(entry.entityId);
    }
    var added = 0;
    for (final MapEntry(key: entity, value: kind) in _kinds.entries) {
      for (final row in await select(kind.table).get()) {
        final json = row.toJson();
        final id = json['id'] as String;
        if (known[entity]?.contains(id) ?? false) continue;
        await writeOutbox(db, entity, id, 'upsert', json, json['updatedAt'] as String);
        added++;
      }
    }
    for (final setting in await select(db.settings).get()) {
      if (!SettingsDao.isSynced(setting.key) || (known[SettingsDao.entity]?.contains(setting.key) ?? false)) continue;
      await writeOutbox(db, SettingsDao.entity, setting.key, 'upsert', {'value': setting.value}, clock.next());
      added++;
    }
    return added;
  });

  Future<bool> _upsert(_Kind kind, SyncChange change) async {
    final db = attachedDatabase;
    final entry = await outboxEntry(db, change.entity, change.id);
    if (entry != null && entry.op == 'delete' && (!kind.natural || entry.hlc.compareTo(change.hlc) >= 0)) {
      return false;
    }
    for (final MapEntry(key: field, value: parent) in kind.parents.entries) {
      final parentId = change.row[field] as String?;
      if (parentId != null && await _row(_kinds[parent]!, parentId) == null) return false;
    }
    // Der Dateiname eines Scans landet später in FileCrypto – nur echte Scan-Namen annehmen, keine Pfade.
    final fileName = change.row['fileName'];
    if (change.entity == AttachmentsDao.entity &&
        fileName != null &&
        !(fileName is String && FileCrypto.isValidName(fileName))) {
      return false;
    }
    final local = await _row(kind, change.id);
    if (local == null || entry == null || entry.op != 'upsert') {
      if (!await _resolveDuplicate(kind, change)) return false;
      await _write(kind, change.row);
      await writeOutbox(
        db,
        change.entity,
        change.id,
        'upsert',
        change.row,
        change.hlc,
        fieldHlc: change.fieldHlc,
        synced: true,
      );
      return true;
    }

    final mine = local.toJson();
    final myClocks = decodeFieldHlc(entry);
    final merged = {...mine};
    final clocks = <String, String>{};
    var tookRemote = false;
    var localWon = false;
    for (final field in mine.keys) {
      if (syncMetaFields.contains(field)) continue;
      final myClock = myClocks[field] ?? entry.hlc;
      final theirClock = change.fieldHlc[field] ?? change.hlc;
      if (change.row.containsKey(field) && theirClock.compareTo(myClock) > 0) {
        merged[field] = change.row[field];
        clocks[field] = theirClock;
        if (mine[field] != change.row[field]) tookRemote = true;
      } else {
        clocks[field] = myClock;
        if (change.row.containsKey(field) && mine[field] != change.row[field]) localWon = true;
      }
    }

    if (!localWon) {
      if (entry.hlc == change.hlc) {
        // Eigener Stand kommt zurück: Das andere Handy hat ihn.
        await markOutboxSynced(db, change.entity, change.id, change.hlc);
        return false;
      }
      if (!tookRemote && entry.hlc.compareTo(change.hlc) > 0) return false;
      await _write(kind, change.row);
      await writeOutbox(
        db,
        change.entity,
        change.id,
        'upsert',
        change.row,
        change.hlc,
        fieldHlc: change.fieldHlc,
        synced: true,
      );
      return tookRemote;
    }

    // Beide Seiten haben gewonnen: neuer Stand, jünger als beide, mit den Zeitstempeln der Felder.
    final hlc = clock.next();
    merged['updatedAt'] = hlc;
    await _write(kind, merged);
    await writeOutbox(db, change.entity, change.id, 'upsert', merged, hlc, fieldHlc: clocks);
    return tookRemote;
  }

  /// Gibt es den natürlichen Schlüssel schon unter anderer ID, gewinnt der neuere Stand; der andere wird
  /// gelöscht (der Löschvermerk geht an die anderen Geräte). `false`, wenn die Änderung verworfen wird.
  Future<bool> _resolveDuplicate(_Kind kind, SyncChange change) async {
    final otherId = await kind.duplicateOf?.call(change.row, change.id);
    if (otherId == null) return true;
    final other = await outboxEntry(attachedDatabase, change.entity, otherId);
    if (other != null && other.hlc.compareTo(change.hlc) >= 0) {
      await writeOutbox(attachedDatabase, change.entity, change.id, 'delete', {'id': change.id}, clock.next());
      return false;
    }
    await erase(kind.table, change.entity, otherId);
    return true;
  }

  Future<bool> _delete(_Kind kind, SyncChange change, List<String> scans) async {
    final db = attachedDatabase;
    final entry = await outboxEntry(db, change.entity, change.id);
    if (entry != null && entry.op == 'delete') return false;
    if (kind.natural && entry != null && entry.hlc.compareTo(change.hlc) >= 0) return false;
    if (change.entity == ChildrenDao.entity) {
      scans.addAll(await _children.remove(change.id));
    } else {
      final row = await _row(kind, change.id);
      if (row is Attachment) scans.add(row.fileName);
      if (row is Examination) {
        // Kommt nur mit dem Kind vor – zur Sicherheit die Befunde mitnehmen.
        await eraseWhere(db.findings, ExaminationsDao.findingEntity, (f) => f.examinationId.equals(change.id));
      }
      await (delete(kind.table)..where((t) => t.id.equals(change.id))).go();
    }
    await writeOutbox(db, change.entity, change.id, 'delete', {'id': change.id}, change.hlc, synced: true);
    return entry != null;
  }

  Future<bool> _upsertSetting(SyncChange change) async {
    final db = attachedDatabase;
    final entry = await outboxEntry(db, SettingsDao.entity, change.id);
    if (!SettingsDao.isSynced(change.id) || (entry != null && entry.hlc.compareTo(change.hlc) >= 0)) {
      if (entry?.hlc == change.hlc) await markOutboxSynced(db, SettingsDao.entity, change.id, change.hlc);
      return false;
    }
    final value = change.row['value'] as String;
    await into(db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: change.id, value: value));
    await writeOutbox(db, SettingsDao.entity, change.id, 'upsert', change.row, change.hlc, synced: true);
    return true;
  }

  Future<bool> _deleteSetting(SyncChange change) async {
    // Wie beim Schreiben: Geräteeigene Einstellungen (App-Sperre, Sicherung, Sync-Stand) darf die Gegenseite nicht
    // anfassen – sonst könnte ein gekoppeltes Handy hier die App-Sperre abschalten.
    if (!SettingsDao.isSynced(change.id)) return false;
    final db = attachedDatabase;
    final entry = await outboxEntry(db, SettingsDao.entity, change.id);
    if (entry != null && entry.hlc.compareTo(change.hlc) >= 0) return false;
    await (delete(db.settings)..where((s) => s.key.equals(change.id))).go();
    await writeOutbox(db, SettingsDao.entity, change.id, 'delete', {'id': change.id}, change.hlc, synced: true);
    return entry != null;
  }

  Future<DataClass?> _row(_Kind kind, String id) =>
      (select(kind.table)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> _write(_Kind kind, Map<String, dynamic> json) async {
    final row = kind.fromJson(json);
    await into(kind.table).insertOnConflictUpdate((row as dynamic).toCompanion(false) as Insertable<DataClass>);
  }

  Future<String?> _duplicate<T extends SyncColumns, D extends DataClass>(
    TableInfo<T, D> table,
    Expression<bool> Function(T t) sameKey,
    String id,
  ) async {
    final idColumn = table.asDslTable.id;
    final row =
        await (selectOnly(table)
              ..addColumns([idColumn])
              ..where(sameKey(table.asDslTable) & idColumn.equals(id).not())
              ..limit(1))
            .getSingleOrNull();
    return row?.read(idColumn);
  }
}
