import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/db/model_extensions.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';

/// Impfungen sichtbar? Solange die Einstellung lädt, gilt der Standard (an).
final vaccinationsEnabledProvider = Provider<bool>(
  (ref) => ref.watch(boolSettingProvider(AppSettings.vaccinations)).value ?? AppSettings.vaccinations.defaultValue,
);

/// Stand aller Impfserien für das aktuelle Kind.
final vaccinationStatusProvider = Provider<List<SeriesStatus>>((ref) {
  final child = ref.watch(currentChildProvider);
  if (child == null) return const [];
  final entries = ref.watch(vaccinationsProvider(child.id)).value ?? const [];
  return const VaccinationScheduleCalculator().build(
    birthDate: child.birthDate,
    today: ref.watch(todayProvider),
    gestationalWeeks: child.gestationalWeeks,
    records: [for (final e in entries) VaccinationRecord(e.date, e.standardVaccine)],
    skipped: decodeSkipped(ref.watch(textSettingProvider(AppSettings.skippedVaccinations(child.id))).value),
  );
});

/// Ausgelassene Impfserien aus der Einstellung (JSON-Liste); Unlesbares zählt als leer.
Set<String> decodeSkipped(String? raw) {
  if (raw == null || raw.isEmpty) return const {};
  try {
    return (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
  } on Object {
    return const {};
  }
}

/// Impfserie auslassen bzw. wieder aufnehmen.
Future<void> setVaccinationSkipped(WidgetRef ref, String childId, String seriesId, {required bool skipped}) async {
  final settings = ref.read(settingsDaoProvider);
  final key = AppSettings.skippedVaccinations(childId).key;
  final current = {...decodeSkipped(await settings.read(key))};
  skipped ? current.add(seriesId) : current.remove(seriesId);
  await settings.write(key, jsonEncode(current.toList()..sort()));
}

/// Sind schon Impfungen eingetragen? Erst dann weist die App auf Nachholbares hin.
final vaccinationHistoryProvider = Provider<bool>((ref) {
  final child = ref.watch(currentChildProvider);
  if (child == null) return false;
  return (ref.watch(vaccinationsProvider(child.id)).value ?? const []).isNotEmpty;
});

/// Eingetragene Impftermine des aktuellen Kindes.
final vaccinationVisitsListProvider = Provider<List<VaccinationVisit>>((ref) {
  final child = ref.watch(currentChildProvider);
  if (child == null) return const [];
  return [
    for (final a in ref.watch(vaccinationAppointmentsProvider(child.id)).value ?? const <VaccinationAppointment>[])
      a.toVisit(),
  ];
});

/// Impfungen für die Zeitleisten (Vorsorge „Alle“ und „Impfungen“) – Nachholbares nur mit eingetragener Historie.
final vaccinationGroupsProvider = Provider<List<VaccinationGroup>>(
  (ref) => groupVaccinations(
    ref.watch(vaccinationStatusProvider),
    today: ref.watch(todayProvider),
    visits: ref.watch(vaccinationVisitsListProvider),
    includeCatchUp: ref.watch(vaccinationHistoryProvider),
  ),
);

extension VaccinationAppointmentVisit on VaccinationAppointment {
  VaccinationVisit toVisit() => VaccinationVisit(id: id, date: date, time: time, doses: doseKeys);
}

/// Der Eintrag, der als Dosis einer Serie an einem Tag zählt (zum Öffnen aus der Serie).
final doseEntryProvider = Provider.autoDispose.family<Vaccination?, (VaccineSeries, DateTime)>((ref, key) {
  final child = ref.watch(currentChildProvider);
  if (child == null) return null;
  final entries = ref.watch(vaccinationsProvider(child.id)).value ?? const <Vaccination>[];
  final (series, date) = key;
  return entries.where((e) => e.date == date && e.standardVaccine.covers(series)).firstOrNull;
});
