import 'package:meta/meta.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/age_window.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';

/// Eine eingetragene Impfung mit einem Standard-Impfstoff.
class VaccinationRecord {
  const new(this.date, this.vaccine);

  final DateTime date;
  final Vaccine vaccine;
}

/// Stand einer Dosis – bewusst neutral formuliert (siehe `vaccination_texts.dart`).
enum DoseStatus {
  /// Eingetragen.
  done,

  /// Laut Impfkalender jetzt empfohlen.
  due,

  /// Bald (innerhalb von 4 Wochen) empfohlen.
  upcoming,

  /// Empfohlener Zeitraum vorbei, kann laut Impfkalender nachgeholt werden.
  catchUp,

  /// Später – erst nach vorherigen Impfungen oder einem bestimmten Alter.
  later,

  /// Laut Impfkalender nicht mehr vorgesehen.
  closed;

  /// Jetzt möglich – empfohlen oder nachholbar.
  bool get isActionable => this == due || this == catchUp;
}

class DoseState {
  const new({required this.spec, required this.number, required this.status, this.date, this.from, this.until});

  final DoseSpec spec;

  /// 1-basiert.
  final int number;
  final DoseStatus status;

  /// Datum der eingetragenen Impfung (bei [DoseStatus.done]).
  final DateTime? date;

  /// Empfohlen bzw. möglich ab.
  final DateTime? from;

  /// Empfohlen bzw. nachholbar bis (inklusive).
  final DateTime? until;
}

class SeriesStatus {
  const new(this.series, this.doses, {this.skipped = false});

  final VaccineSeries series;
  final List<DoseState> doses;

  /// Eltern lassen diese Impfung aus – keine Hinweise, Termine oder Erinnerungen mehr.
  final bool skipped;

  DoseState? get next => doses.where((d) => d.status != DoseStatus.done).firstOrNull;

  bool get complete => next == null;

  int get doneCount => doses.where((d) => d.status == DoseStatus.done).length;

  DoseStatus get status => next?.status ?? DoseStatus.done;

  /// Nicht mehr vorgesehene Serien ohne Einträge blendet die App aus.
  bool get isRelevant => doneCount > 0 || status != DoseStatus.closed;

  /// Wann die nächste Dosis ansteht (für Sortierung und Gruppierung).
  DateTime? get nextDate => next?.from ?? doses.lastOrNull?.date;
}

/// Berechnet aus Geburtsdatum und eingetragenen Impfungen den Stand jeder
/// Impfserie des STIKO-Impfkalenders. Gibt den Kalender nur wieder – keine
/// medizinische Bewertung, keine Kontraindikationen, keine Indikationen.
class VaccinationScheduleCalculator {
  const new({this.schedule});

  final List<VaccineSeries>? schedule;

  static const upcomingDays = 28;

  /// Ein Nachholzeitraum, der erst später endet, steht ohne Ende da: „bis zum 18. Geburtstag“ hilft beim Säugling
  /// nicht weiter (sonst stünde dort „nachholbar bis 2044“).
  static const catchUpHorizonDays = 365;

  List<SeriesStatus> build({
    required DateTime birthDate,
    required DateTime today,
    required List<VaccinationRecord> records,
    int? gestationalWeeks,
    Set<String> skipped = const {},
  }) {
    final birth = dateOnly(birthDate);
    final now = dateOnly(today);
    final premature = gestationalWeeks != null && gestationalWeeks < 37;
    return [
      for (final series in schedule ?? vaccinationSchedule)
        _series(
          series,
          birth,
          now,
          premature,
          // Ein Tag zählt einmal je Serie, auch bei doppelten Einträgen.
          ({
            for (final r in records)
              if (r.vaccine.covers(series) && !dateOnly(r.date).isBefore(series.countsFrom.from(birth)))
                dateOnly(r.date),
          }.toList()..sort()),
          skipped: skipped.contains(series.id),
        ),
    ];
  }

  SeriesStatus _series(
    VaccineSeries series,
    DateTime birth,
    DateTime now,
    bool premature,
    List<DateTime> given, {
    required bool skipped,
  }) {
    final specs = series.dosesFor(premature: premature);
    final catchUpEnd = series.id == rsvSeries.id ? _rsvSeasonEnd(birth) : addDays(series.catchUpUntil.from(birth), -1);
    final states = <DoseState>[];
    // Tag der vorherigen Dosis: eingetragen oder – bei offenen Dosen – frühestens möglich (nicht vor heute).
    DateTime? previous;
    var openSeen = false;
    for (var i = 0; i < specs.length; i++) {
      final spec = specs[i];
      if (i < given.length) {
        states.add(DoseState(spec: spec, number: i + 1, status: DoseStatus.done, date: given[i]));
        previous = given[i];
        continue;
      }
      final window = series.id == rsvSeries.id ? _rsvWindow(birth) : spec.recommended.resolve(birth);
      var earliest = window.first;
      if (previous != null) {
        final byInterval = addDays(previous, spec.minIntervalDays);
        if (byInterval.isAfter(earliest)) earliest = byInterval;
      }
      if (openSeen) {
        // Erst nach der vorherigen Dosis – nur zur Orientierung, mit Mindestabstand ab deren frühestem Tag.
        states.add(DoseState(spec: spec, number: i + 1, status: DoseStatus.later, from: earliest));
        previous = earliest;
        continue;
      }
      openSeen = true;
      previous = earliest.isBefore(now) ? now : earliest;
      final dueUntil = window.last.isBefore(earliest) ? addDays(earliest, upcomingDays) : window.last;
      final DoseStatus status;
      DateTime? until;
      if (now.isAfter(catchUpEnd)) {
        status = DoseStatus.closed;
      } else if (now.isBefore(earliest)) {
        status = daysBetween(now, earliest) <= upcomingDays ? DoseStatus.upcoming : DoseStatus.later;
        until = dueUntil;
      } else if (!now.isAfter(dueUntil)) {
        status = DoseStatus.due;
        until = dueUntil;
      } else {
        status = DoseStatus.catchUp;
        until = daysBetween(now, catchUpEnd) <= catchUpHorizonDays ? catchUpEnd : null;
      }
      states.add(DoseState(spec: spec, number: i + 1, status: status, from: earliest, until: until));
    }
    return SeriesStatus(series, states, skipped: skipped);
  }

  /// RSV-Saison: Oktober bis März. Geburt April–September: Gabe im Herbst vor
  /// der ersten Saison; Geburt Oktober–März: möglichst bald nach der Geburt.
  static DateRange _rsvWindow(DateTime birth) {
    if (birth.month >= 4 && birth.month <= 9) {
      final start = DateTime.utc(birth.year, 9);
      return DateRange(birth.isAfter(start) ? birth : start, DateTime.utc(birth.year, 11, 30));
    }
    return DateRange(birth, addDays(birth, 10));
  }

  /// Letzter Tag der ersten RSV-Saison (31. März).
  static DateTime _rsvSeasonEnd(DateTime birth) => DateTime.utc(birth.month >= 4 ? birth.year + 1 : birth.year, 3, 31);
}

/// Für Übersicht, Agenda und Erinnerungen: die nächste Dosis ist empfohlen, bald
/// oder später dran. Nachholbares nur mit eingetragener Historie; ohne Historie
/// nur die erste Dosis – sonst würden Folgeimpfungen angekündigt, die längst
/// gegeben wurden.
bool isAgendaRelevant(SeriesStatus s, {required bool hasHistory}) {
  final next = s.next;
  if (next == null || next.from == null || !s.isRelevant || s.skipped) return false;
  return switch (next.status) {
    DoseStatus.done || DoseStatus.closed => false,
    DoseStatus.catchUp => hasHistory,
    _ => hasHistory || next.number == 1,
  };
}

/// Verweis auf eine Dosis einer Impfserie, z. B. `six_in_one:2`.
@immutable
class DoseKey {
  const new(this.seriesId, this.number);

  final String seriesId;

  /// 1-basiert.
  final int number;

  static DoseKey? tryParse(String text) {
    final i = text.lastIndexOf(':');
    if (i <= 0) return null;
    final number = int.tryParse(text.substring(i + 1));
    return number == null || number < 1 ? null : DoseKey(text.substring(0, i), number);
  }

  String encode() => '$seriesId:$number';

  @override
  bool operator ==(Object other) => other is DoseKey && other.seriesId == seriesId && other.number == number;

  @override
  int get hashCode => Object.hash(seriesId, number);

  @override
  String toString() => encode();
}

/// Eine Dosis mit ihrer Serie.
typedef SeriesDose = ({SeriesStatus series, DoseState dose});

extension SeriesDoseKey on SeriesDose {
  DoseKey get key => DoseKey(series.series.id, dose.number);
}

extension SeriesDoseDates on Iterable<SeriesDose> {
  /// Frühester Beginn; Dosen ohne Beginn zählen ab [today].
  DateTime earliestFrom(DateTime today) => ([for (final d in this) d.dose.from ?? today]..sort()).first;

  /// Frühestes Ende (empfohlen bzw. nachholbar bis) – `null`, wenn keine Dosis eines hat.
  DateTime? get earliestUntil => ([for (final d in this) ?d.dose.until]..sort()).firstOrNull;
}

/// Zeitraum, der für alle [doses] passt (ohne gemeinsamen Zeitraum: keiner).
DateRange? commonDoseWindow(List<SeriesDose> doses) {
  final from = [for (final d in doses) ?d.dose.from]..sort();
  final until = [for (final d in doses) ?d.dose.until]..sort();
  if (from.isEmpty || until.isEmpty || until.first.isBefore(from.last)) return null;
  return DateRange(from.last, until.first);
}

/// Eingetragener Impftermin (unabhängig von der Datenbank).
class VaccinationVisit {
  const new({required this.id, required this.date, required this.doses, this.time});

  final String id;
  final DateTime date;

  /// `HH:mm`
  final String? time;
  final Set<DoseKey> doses;

  /// Der Termin ist heute oder vorbei – jetzt lässt sich eintragen, wie es war.
  bool isDue(DateTime today) => !dateOnly(date).isAfter(today);

  /// Dosen des Termins, die noch nicht eingetragen sind (leer = erledigt).
  List<SeriesDose> pending(List<SeriesStatus> all) => [
    for (final s in all)
      for (final d in s.doses)
        if (!s.skipped && d.status != DoseStatus.done && doses.contains(DoseKey(s.series.id, d.number)))
          (series: s, dose: d),
  ];
}

enum VaccinationGroupKind {
  /// Eingetragene Impfungen eines Tages.
  done,

  /// Dosen eines eingetragenen Termins.
  planned,

  /// Offene Dosen mit gleichem empfohlenem Beginn.
  open,
}

/// Mehrere Impfungen, die zusammen angezeigt werden (z. B. „mit 2 Monaten“).
class VaccinationGroup {
  const new({required this.kind, required this.date, required this.doses, this.visit});

  final VaccinationGroupKind kind;

  /// Impfdatum, Termin bzw. empfohlen ab.
  final DateTime date;
  final List<SeriesDose> doses;
  final VaccinationVisit? visit;

  /// Der wichtigste Stand der Gruppe – bestimmt Chip und Farbe.
  DoseStatus get status {
    if (kind == VaccinationGroupKind.done) return DoseStatus.done;
    for (final s in const [DoseStatus.due, DoseStatus.catchUp, DoseStatus.upcoming, DoseStatus.later]) {
      if (doses.any((d) => d.dose.status == s)) return s;
    }
    return doses.first.dose.status;
  }

  /// Empfohlen bzw. nachholbar bis (frühestes Ende).
  DateTime? get until => doses.earliestUntil;
}

/// Alle Impfungen für die Zeitleiste: eingetragene nach Tag, eingetragene
/// Termine, offene Dosen nach empfohlenem Beginn – was jetzt möglich ist, steht wie in der Übersicht in einer
/// Gruppe bei [today] (ein Termin für alles). [includeCatchUp]: auch nachholbare Dosen (nur sinnvoll, wenn die
/// bisherigen Impfungen eingetragen sind).
List<VaccinationGroup> groupVaccinations(
  List<SeriesStatus> series, {
  required DateTime today,
  List<VaccinationVisit> visits = const [],
  bool includeCatchUp = true,
}) {
  final relevant = series.where((s) => s.isRelevant).toList();
  final done = <DateTime, List<SeriesDose>>{};
  final now = dateOnly(today);
  final open = <DateTime, List<SeriesDose>>{};
  final covered = <DoseKey>{};
  final groups = <VaccinationGroup>[];
  for (final v in visits) {
    final pending = v.pending(relevant);
    if (pending.isEmpty) continue;
    covered.addAll(pending.map((d) => d.key));
    groups.add(VaccinationGroup(kind: VaccinationGroupKind.planned, date: v.date, doses: pending, visit: v));
  }
  for (final s in relevant) {
    // Ohne Historie fehlt bei Nachholbarem auch jede Folgedosis – sonst stünde „6-fach (3.)“ ohne die 1. und 2. da.
    final showOpen = !s.skipped && (includeCatchUp || s.status != DoseStatus.catchUp);
    for (final d in s.doses) {
      final dose = (series: s, dose: d);
      if (d.status == DoseStatus.done) {
        done.putIfAbsent(dateOnly(d.date!), () => []).add(dose);
      } else if (showOpen && !covered.contains(dose.key) && d.from != null && d.status != DoseStatus.closed) {
        open.putIfAbsent(d.status.isActionable ? now : dateOnly(d.from!), () => []).add(dose);
      }
    }
  }
  groups
    ..addAll([
      for (final e in done.entries) VaccinationGroup(kind: VaccinationGroupKind.done, date: e.key, doses: e.value),
      for (final e in open.entries) VaccinationGroup(kind: VaccinationGroupKind.open, date: e.key, doses: e.value),
    ])
    ..sort((a, b) => a.date.compareTo(b.date));
  return groups;
}
