import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

/// Eingetragene Impfungen und geplante Impftermine. Termin erledigen: `VaccinationVisits`.
class VaccinationsRepository {
  new(this._vaccinations, this._appointments);

  final VaccinationsDao _vaccinations;
  final VaccinationAppointmentsDao _appointments;

  Stream<List<Vaccination>> watchForChild(String childId) => _vaccinations.watchForChild(childId);

  Future<Vaccination?> byId(String id) => _vaccinations.byId(id);

  /// Neu anlegen ([id] = `null`) oder ändern; [vaccine] ist eine ID aus `Vaccines`.
  Future<Vaccination> save({
    required String childId,
    required DateTime date,
    required String vaccine,
    String? id,
    String? productName,
    String? batchNumber,
    String? practiceName,
    String? note,
  }) => _vaccinations.save(
    childId: childId,
    date: date,
    vaccine: vaccine,
    id: id,
    productName: productName,
    batchNumber: batchNumber,
    practiceName: practiceName,
    note: note,
  );

  Future<void> remove(String id) => _vaccinations.remove(id);

  Stream<List<VaccinationAppointment>> watchAppointments(String childId) => _appointments.watchForChild(childId);

  /// Impftermin neu anlegen ([id] = `null`) oder ändern; [doses] darf nicht leer sein.
  Future<VaccinationAppointment> saveAppointment({
    required String childId,
    required DateTime date,
    required Set<DoseKey> doses,
    String? id,
    String? time,
  }) => _appointments.save(childId: childId, date: date, doses: doses, id: id, time: time);
}

final vaccinationsRepositoryProvider = Provider((ref) {
  final daos = ref.watch(daosProvider);
  return VaccinationsRepository(daos.vaccinations, daos.vaccinationAppointments);
});

final vaccinationsProvider = StreamProvider.family<List<Vaccination>, String>(
  (ref, childId) => ref.watch(vaccinationsRepositoryProvider).watchForChild(childId),
);

final vaccinationAppointmentsProvider = StreamProvider.family<List<VaccinationAppointment>, String>(
  (ref, childId) => ref.watch(vaccinationsRepositoryProvider).watchAppointments(childId),
);
