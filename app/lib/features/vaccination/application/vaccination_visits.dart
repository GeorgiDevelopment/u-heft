import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

/// Impftermine eintragen und abschließen.
class VaccinationVisits {
  const new(this.daos);

  final Daos daos;

  /// „Wie geplant geimpft“: je Dosis eine Impfung mit dem Standard-Impfstoff der Serie
  /// am Termindatum, danach ist der Termin erledigt – alles in einer Transaktion.
  Future<void> completeAsPlanned({
    required String childId,
    required VaccinationVisit visit,
    required List<SeriesDose> doses,
  }) => daos.transaction(() async {
    for (final d in doses) {
      await daos.vaccinations.save(childId: childId, date: visit.date, vaccine: d.series.series.vaccine.id);
    }
    await daos.vaccinationAppointments.remove(visit.id);
  });

  Future<void> remove(String visitId) => daos.vaccinationAppointments.remove(visitId);
}

final vaccinationVisitsProvider = Provider((ref) => VaccinationVisits(ref.watch(daosProvider)));

/// Serie zu einer ID (für Termine aus der Datenbank).
VaccineSeries? seriesById(String id) => vaccinationSchedule.where((s) => s.id == id).firstOrNull;
