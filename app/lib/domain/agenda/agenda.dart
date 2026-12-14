import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

/// Etwas, das ansteht: eine Untersuchung oder Impfungen – auch am selben Tag getrennt, weil beide ihr eigenes
/// Ergebnis und ihren eigenen Termin haben. Grundlage für „Nächster Termin“ und „Weitere Termine“.
sealed class AgendaItem {
  const new();

  DateTime get today;

  /// Eingetragener Termin (Tag).
  DateTime? get appointment;

  /// `HH:mm`
  String? get appointmentTime;

  /// Beginn des empfohlenen Zeitraums.
  DateTime get start;

  /// Termin bzw. Beginn des empfohlenen Zeitraums.
  DateTime get date => appointment ?? start;

  /// Bis wann es empfohlen bzw. noch möglich ist.
  DateTime? get deadline;

  /// Jetzt dran, aber ohne Termin.
  bool get needsAttention;

  /// Ausgelassen, aber noch möglich – wird grau gezeigt, damit man es zurückholen kann.
  bool get skipped => false;

  /// Der Termin ist vorbei, ein Ergebnis fehlt noch.
  bool get needsResult => !skipped && appointment != null && appointment!.isBefore(today);

  /// Der Termin ist heute oder vorbei: Die Karte fragt nach dem Ergebnis statt nach einem Termin. Eintragen lässt
  /// sich eine Untersuchung schon früher (`ScheduleEntry.canEnterResult`).
  bool get appointmentReached => !skipped && appointment != null && !appointment!.isAfter(today);
}

class ExamAgendaItem extends AgendaItem {
  const new(this.entry, {this.appointmentTime});

  final ScheduleEntry entry;

  @override
  final String? appointmentTime;

  @override
  DateTime get today => entry.today;

  @override
  DateTime? get appointment => entry.progress.plannedDate == null ? null : dateOnly(entry.progress.plannedDate!);

  @override
  DateTime get start => entry.window.first;

  @override
  DateTime get deadline => entry.status == ExamStatus.overdue ? entry.tolerance.last : entry.window.last;

  @override
  bool get needsAttention => entry.status.needsAttention && !needsResult;

  @override
  bool get skipped => entry.status == ExamStatus.declined;
}

class VaccinationAgendaItem extends AgendaItem {
  const new(this.today, this.doses, {this.visit, this.sameDayExam});

  @override
  final DateTime today;

  /// Offene Dosen (bei einem Termin: die noch nicht eingetragenen).
  final List<SeriesDose> doses;
  final VaccinationVisit? visit;

  /// Kinderarzt-Untersuchung mit Termin am selben Tag („Zusammen mit der U5“).
  final ExamDefinition? sameDayExam;

  @override
  DateTime? get appointment => visit == null ? null : dateOnly(visit!.date);

  @override
  String? get appointmentTime => visit?.time;

  @override
  DateTime get start {
    final first = doses.earliestFrom(today);
    // Was jetzt möglich ist, steht bei heute – wie in der Zeitleiste (sonst hieße es z. B. „Impfungen · 2 Monate“).
    return first.isBefore(today) && doses.any((d) => d.dose.status.isActionable) ? today : first;
  }

  @override
  DateTime? get deadline => doses.earliestUntil;

  @override
  bool get needsAttention => visit == null && doses.any((d) => d.dose.status.isActionable);
}

/// Kinderarzt-Untersuchungen mit Termin, zu denen sich [doses] gut legen lassen: von einer Woche vor dem Beginn bis 60 Tage
/// danach. Ist eine Dosis schon dran, zählt heute als Beginn – sonst fiele jeder Termin aus einem lange offenen
/// Zeitraum heraus.
List<ScheduleEntry> examsNearDoses(List<ScheduleEntry> schedule, List<SeriesDose> doses, DateTime today) {
  final earliest = doses.earliestFrom(today);
  final start = earliest.isBefore(today) ? today : earliest;
  return [
    for (final e in schedule)
      if (e.definition.allowsVaccination && e.status == ExamStatus.planned && e.progress.plannedDate != null)
        if (daysBetween(start, e.progress.plannedDate!) case final days when days >= -7 && days <= 60) e,
  ];
}

/// Stellt zusammen, was ansteht – das Wichtigste zuerst:
/// 1. Termin vorbei, Ergebnis fehlt,
/// 2. Termin in den nächsten [soonDays] Tagen,
/// 3. jetzt empfohlen bzw. überfällig ohne Termin (nach Frist),
/// 4. alles Weitere nach Termin bzw. Beginn,
/// 5. Ausgelassenes, solange es noch möglich ist (zum Zurückholen).
///
/// Ein Termin mit Impfungen am Tag eines Kinderarzt-Termins folgt direkt auf die Untersuchung.
/// Impfungen nur, wenn [vaccinationsEnabled].
List<AgendaItem> buildAgenda({
  required List<ScheduleEntry> schedule,
  required DateTime today,
  List<SeriesStatus> vaccinations = const [],
  List<VaccinationVisit> visits = const [],
  Map<String, String?> plannedTimes = const {},
  bool hasHistory = false,
  bool vaccinationsEnabled = true,
  int soonDays = 14,
  int resultDays = 60,
}) {
  final now = dateOnly(today);
  final series = vaccinationsEnabled ? vaccinations.where((s) => s.isRelevant).toList() : const <SeriesStatus>[];
  // Termine mit noch offenen Dosen.
  final open = <VaccinationVisit, List<SeriesDose>>{
    for (final v in vaccinationsEnabled ? visits : const <VaccinationVisit>[])
      if (v.pending(series) case final p when p.isNotEmpty) v: p,
  };
  final covered = {for (final p in open.values) ...p.map((d) => d.key)};

  final items = <AgendaItem>[];
  final examDays = <DateTime, ExamDefinition>{};
  for (final e in schedule) {
    final planned = e.progress.plannedDate == null ? null : dateOnly(e.progress.plannedDate!);
    final awaitingResult =
        planned != null &&
        planned.isBefore(now) &&
        e.status != ExamStatus.done &&
        e.status != ExamStatus.declined &&
        daysBetween(planned, now) <= resultDays;
    final skipped = e.status == ExamStatus.declined && !now.isAfter(e.tolerance.last);
    if (!awaitingResult && !skipped && !(e.status.isOpen || e.status == ExamStatus.later)) continue;
    if (planned != null && !skipped && e.definition.allowsVaccination) {
      examDays.putIfAbsent(planned, () => e.definition);
    }
    items.add(ExamAgendaItem(e, appointmentTime: plannedTimes[e.definition.id]));
  }
  for (final MapEntry(key: visit, value: doses) in open.entries) {
    items.add(VaccinationAgendaItem(now, doses, visit: visit, sameDayExam: examDays[dateOnly(visit.date)]));
  }
  // Offene Dosen ohne Termin: alles Empfohlene/Nachholbare zusammen, sonst nach Beginn.
  final byStart = <DateTime?, List<SeriesDose>>{};
  for (final s in series) {
    if (!isAgendaRelevant(s, hasHistory: hasHistory)) continue;
    final dose = (series: s, dose: s.next!);
    if (covered.contains(dose.key)) continue;
    final actionable = dose.dose.status.isActionable;
    byStart.putIfAbsent(actionable ? null : dateOnly(dose.dose.from!), () => []).add(dose);
  }
  for (final doses in byStart.values) {
    items.add(VaccinationAgendaItem(now, doses));
  }

  int tier(AgendaItem i) {
    if (i.skipped) return 4;
    if (i.needsResult) return 0;
    final a = i.appointment;
    if (a != null && daysBetween(now, a) <= soonDays) return 1;
    if (i.needsAttention) return 2;
    return 3;
  }

  // Jetzt dran: nach Frist – ohne nahe Frist (z. B. lange nachholbar) nach allem mit Frist.
  int byDeadline(AgendaItem a, AgendaItem b) => switch ((a.deadline, b.deadline)) {
    (final x?, final y?) => x.compareTo(y),
    (_?, null) => -1,
    (null, _?) => 1,
    _ => a.date.compareTo(b.date),
  };

  return items..sort((a, b) {
    final ta = tier(a);
    final tb = tier(b);
    if (ta != tb) return ta.compareTo(tb);
    final c = ta == 2 ? byDeadline(a, b) : a.date.compareTo(b.date);
    if (c != 0) return c;
    // Bei Gleichstand: Untersuchung vor Impfung, Kinderarzt vor Zahnarzt/Screening.
    return switch ((a, b)) {
      (ExamAgendaItem(), VaccinationAgendaItem()) => -1,
      (VaccinationAgendaItem(), ExamAgendaItem()) => 1,
      (final ExamAgendaItem x, final ExamAgendaItem y) => x.entry.definition.kind.index.compareTo(
        y.entry.definition.kind.index,
      ),
      _ => 0,
    };
  });
}
