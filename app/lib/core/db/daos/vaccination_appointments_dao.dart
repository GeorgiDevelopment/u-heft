import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

part 'vaccination_appointments_dao.g.dart';

/// Eingetragene Impftermine eines Kindes.
@DriftAccessor(tables: [VaccinationAppointments])
class VaccinationAppointmentsDao extends SyncAccessor with _$VaccinationAppointmentsDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'vaccination_appointment';

  Stream<List<VaccinationAppointment>> watchForChild(String childId) =>
      (select(vaccinationAppointments)
            ..where((a) => a.childId.equals(childId) & a.deletedAt.isNull())
            ..orderBy([(a) => OrderingTerm.asc(a.date), (a) => OrderingTerm.asc(a.createdAt)]))
          .watch();

  Future<VaccinationAppointment?> byId(String id) =>
      (select(vaccinationAppointments)..where((a) => a.id.equals(id))).getSingleOrNull();

  /// Neu anlegen ([id] = `null`) oder ändern.
  Future<VaccinationAppointment> save({
    required String childId,
    required DateTime date,
    required Set<DoseKey> doses,
    String? id,
    String? time,
    String? practiceName,
    String? note,
  }) => transaction(() async {
    if (doses.isEmpty) throw ArgumentError.value(doses, 'doses', 'mindestens eine Dosis');
    final existing = id == null ? null : await byId(id);
    final rowId = existing?.id ?? newId();
    final hlc = clock.next();
    String? text(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    return await upsert(
      vaccinationAppointments,
      entity,
      rowId,
      VaccinationAppointmentsCompanion.insert(
        id: rowId,
        createdAt: existing?.createdAt ?? now(),
        updatedAt: hlc,
        childId: childId,
        date: dateOnly(date),
        time: Value(text(time)),
        doses: jsonEncode([for (final d in doses) d.encode()]..sort()),
        practiceName: Value(text(practiceName)),
        note: Value(text(note)),
      ),
      hlc,
    );
  });

  Future<void> remove(String id) => erase(vaccinationAppointments, entity, id);
}
