/// Hilfen zum Lesen von Spalten der Drift-Zeilen.
library;

import 'dart:convert';

import 'package:uheft/core/db/database.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

/// Standard-Impfstoff einer eingetragenen Impfung (Spalte `vaccine`).
extension VaccinationVaccine on Vaccination {
  /// Seit Schema v4 sind nur IDs aus [Vaccines] gespeichert (der DAO lehnt andere ab).
  Vaccine get standardVaccine => Vaccines.byId[vaccine]!;
}

/// Dosen eines Impftermins (Spalte `doses`).
extension VaccinationAppointmentDoses on VaccinationAppointment {
  Set<DoseKey> get doseKeys => {
    for (final s in (jsonDecode(doses) as List<dynamic>).cast<String>()) ?DoseKey.tryParse(s),
  };
}
