import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';

part 'examinations_dao.g.dart';

/// Untersuchungen mit ihren Formularwerten (Befunde).
@DriftAccessor(tables: [Examinations, Findings])
class ExaminationsDao extends SyncAccessor with _$ExaminationsDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'examination';
  static const findingEntity = 'finding';

  Stream<List<Examination>> watchForChild(String childId) =>
      (select(examinations)..where((e) => e.childId.equals(childId) & e.deletedAt.isNull())).watch();

  SimpleSelectStatement<$ExaminationsTable, Examination> _one(String childId, String examId) => select(examinations)
    ..where((e) => e.childId.equals(childId) & e.examId.equals(examId) & e.deletedAt.isNull())
    // Doppelte (zwei Geräte vor dem ersten Abgleich): überall dieselbe nehmen.
    ..orderBy([(e) => OrderingTerm.asc(e.id)])
    ..limit(1);

  Stream<Examination?> watchOne(String childId, String examId) => _one(childId, examId).watchSingleOrNull();

  Future<Examination?> one(String childId, String examId) => _one(childId, examId).getSingleOrNull();

  /// Liefert den Datensatz einer Untersuchung und legt ihn bei Bedarf an.
  Future<Examination> ensure(String childId, String examId) => transaction(() async {
    final existing = await one(childId, examId);
    if (existing != null) return existing;
    final id = naturalId(entity, [childId, examId]);
    final hlc = clock.next();
    return await upsert(
      examinations,
      entity,
      id,
      ExaminationsCompanion.insert(id: id, createdAt: now(), updatedAt: hlc, childId: childId, examId: examId),
      hlc,
    );
  });

  Future<Examination> save(Examination exam) {
    final hlc = clock.next();
    return upsert(examinations, entity, exam.id, exam.copyWith(updatedAt: hlc), hlc);
  }

  // ------------------------------------------------------------- Befunde

  Stream<Map<String, Object?>> watchFindings(String examinationId) =>
      (select(findings)..where((f) => f.examinationId.equals(examinationId) & f.deletedAt.isNull())).watch().map(
        (rows) => {for (final r in rows) r.itemId: jsonDecode(r.value)},
      );

  Future<Map<String, Object?>> findingsOf(String examinationId) async {
    final rows = await (select(
      findings,
    )..where((f) => f.examinationId.equals(examinationId) & f.deletedAt.isNull())).get();
    return {for (final r in rows) r.itemId: jsonDecode(r.value)};
  }

  /// Setzt einen Formularwert. `null`, `false` und leerer Text entfernen ihn.
  Future<void> setFinding(String examinationId, String itemId, Object? value) => transaction(() async {
    final existing = await (select(
      findings,
    )..where((f) => f.examinationId.equals(examinationId) & f.itemId.equals(itemId))).getSingleOrNull();
    final remove = value == null || value == false || (value is String && value.trim().isEmpty);
    if (remove) {
      if (existing != null) await erase(findings, findingEntity, existing.id);
      return;
    }
    final hlc = clock.next();
    final encoded = jsonEncode(value);
    if (existing != null) {
      await upsert(
        findings,
        findingEntity,
        existing.id,
        existing.copyWith(value: encoded, updatedAt: hlc, deletedAt: const Value(null)),
        hlc,
      );
      return;
    }
    final id = naturalId(findingEntity, [examinationId, itemId]);
    await upsert(
      findings,
      findingEntity,
      id,
      FindingsCompanion.insert(
        id: id,
        createdAt: now(),
        updatedAt: hlc,
        examinationId: examinationId,
        itemId: itemId,
        value: encoded,
      ),
      hlc,
    );
  });

  /// Schreibt nur die geänderten Formularwerte (alles in einer Transaktion).
  Future<void> applyFindings(String examinationId, Map<String, Object?> values) => transaction(() async {
    final previous = await findingsOf(examinationId);
    for (final id in {...previous.keys, ...values.keys}) {
      if (previous[id] != values[id]) await setFinding(examinationId, id, values[id]);
    }
  });
}
