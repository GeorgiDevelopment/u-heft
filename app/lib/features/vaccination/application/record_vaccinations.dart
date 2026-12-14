import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

/// Impfungen eines Tages eintragen: eine Zeile je Standard-Impfstoff, alles in einer Transaktion.
class RecordVaccinations {
  const new(this.daos);

  final Daos daos;

  /// [visitId]: Der geplante Impftermin ist damit erledigt und wird entfernt.
  /// Handelsname und Charge gelten nur, wenn genau ein Impfstoff eingetragen wird.
  Future<void> call({
    required String childId,
    required DateTime date,
    required List<Vaccine> vaccines,
    String? practiceName,
    String? note,
    String? productName,
    String? batchNumber,
    String? visitId,
  }) => daos.transaction(() async {
    if (vaccines.isEmpty) throw ArgumentError.value(vaccines, 'vaccines', 'mindestens ein Impfstoff');
    final single = vaccines.length == 1;
    for (final v in vaccines) {
      await daos.vaccinations.save(
        childId: childId,
        date: date,
        vaccine: v.id,
        practiceName: practiceName,
        note: note,
        productName: single ? productName : null,
        batchNumber: single ? batchNumber : null,
      );
    }
    if (visitId != null) await daos.vaccinationAppointments.remove(visitId);
  });
}

final recordVaccinationsProvider = Provider((ref) => RecordVaccinations(ref.watch(daosProvider)));

/// Vorauswahl beim Eintragen: die Standard-Impfstoffe der Serien, die laut Impfkalender jetzt empfohlen sind.
List<Vaccine> dueVaccines(List<SeriesStatus> status) {
  final due = {
    for (final s in status)
      if (!s.skipped && s.status == DoseStatus.due) s.series.vaccine,
  };
  return [
    for (final v in Vaccines.all)
      if (due.contains(v)) v,
  ];
}

/// Nächste Dosis, für die [vaccine] zählen würde, z. B. „2. Impfung“ (nur bei eindeutiger Serie).
String? nextDoseLabel(Vaccine vaccine, List<SeriesStatus> status) {
  final series = status.where((s) => s.series.vaccine == vaccine).firstOrNull;
  if (series == null || series.series.doses.length == 1) return null;
  return series.next?.spec.label;
}
