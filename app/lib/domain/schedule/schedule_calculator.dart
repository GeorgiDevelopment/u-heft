import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/age.dart';

enum ExamStatus {
  /// Wahrgenommen.
  done,

  /// Eltern haben die Untersuchung abgelehnt („Eltern wünschen keine …“).
  declined,

  /// Termin vereinbart, noch nicht wahrgenommen.
  planned,

  /// Jetzt im empfohlenen Zeitfenster.
  due,

  /// Zeitfenster vorbei, aber innerhalb der Toleranz noch möglich.
  overdue,

  /// Auch die Toleranz ist abgelaufen.
  missed,

  /// Zeitfenster beginnt in den nächsten [ScheduleCalculator.upcomingDays] Tagen.
  upcoming,

  /// Liegt weiter in der Zukunft.
  later;

  bool get isOpen => this == due || this == overdue || this == upcoming || this == planned;

  bool get needsAttention => this == due || this == overdue;
}

/// Was über eine Untersuchung bekannt ist (unabhängig von der Datenbank).
class ExamProgress {
  const new({this.performedDate, this.plannedDate, this.declined = false});

  final DateTime? performedDate;
  final DateTime? plannedDate;
  final bool declined;
}

class ScheduleEntry {
  const new({
    required this.definition,
    required this.window,
    required this.tolerance,
    required this.status,
    required this.progress,
    required this.today,
  });

  final ExamDefinition definition;
  final DateRange window;
  final DateRange tolerance;
  final ExamStatus status;
  final ExamProgress progress;
  final DateTime today;

  /// Ein Ergebnis lässt sich eintragen: sobald der Termin da ist (auch außerhalb des empfohlenen Zeitraums), ohne
  /// Termin, sobald die Untersuchung möglich ist.
  bool get canEnterResult {
    if (status == ExamStatus.done || status == ExamStatus.declined) return false;
    final planned = progress.plannedDate;
    return planned != null ? !dateOnly(planned).isAfter(today) : !today.isBefore(tolerance.first);
  }

  /// Vorschlag für den Tag der Untersuchung: ein erreichter Termin, sonst heute.
  DateTime get resultDate {
    final planned = progress.plannedDate;
    return planned != null && !dateOnly(planned).isAfter(today) ? planned : today;
  }

  int get daysUntilStart => daysBetween(today, window.first);

  int get daysUntilEnd => daysBetween(today, window.last);

  int get daysUntilToleranceEnd => daysBetween(today, tolerance.last);
}

class ScheduleCalculator {
  const new({this.upcomingDays = 30});

  final int upcomingDays;

  List<ScheduleEntry> build({
    required DateTime birthDate,
    required DateTime today,
    Map<String, ExamProgress> progress = const {},
    Iterable<ExamDefinition> catalog = examCatalog,
  }) {
    final t = dateOnly(today);
    return [for (final def in catalog) _entry(def, dateOnly(birthDate), t, progress[def.id] ?? const ExamProgress())];
  }

  ScheduleEntry _entry(ExamDefinition def, DateTime birth, DateTime today, ExamProgress p) {
    final window = def.window.resolve(birth);
    final tolerance = def.effectiveTolerance.resolve(birth);
    return ScheduleEntry(
      definition: def,
      window: window,
      tolerance: tolerance,
      status: _status(window, tolerance, today, p),
      progress: p,
      today: today,
    );
  }

  ExamStatus _status(DateRange window, DateRange tolerance, DateTime today, ExamProgress p) {
    if (p.performedDate != null) return ExamStatus.done;
    if (p.declined) return ExamStatus.declined;
    final planned = p.plannedDate;
    if (planned != null && !dateOnly(planned).isBefore(today)) return ExamStatus.planned;
    if (window.contains(today)) return ExamStatus.due;
    if (today.isAfter(window.last)) {
      return today.isAfter(tolerance.last) ? ExamStatus.missed : ExamStatus.overdue;
    }
    return daysBetween(today, window.first) <= upcomingDays ? ExamStatus.upcoming : ExamStatus.later;
  }

  /// Die Untersuchung, um die sich Eltern als Nächstes kümmern sollten:
  /// zuerst überfällige, dann fällige, dann geplante, dann die nächste künftige.
  static ScheduleEntry? nextRelevant(List<ScheduleEntry> entries) {
    // Frist zuerst; bei gleicher Frist die Kinderarzt-Untersuchung vor Zahnarzt/Screening.
    int byDeadline(ScheduleEntry a, ScheduleEntry b) {
      final c = a.tolerance.last.compareTo(b.tolerance.last);
      if (c != 0) return c;
      return a.definition.kind.index.compareTo(b.definition.kind.index);
    }

    for (final s in [ExamStatus.overdue, ExamStatus.due, ExamStatus.planned]) {
      final match = entries.where((e) => e.status == s).toList()..sort(byDeadline);
      if (match.isNotEmpty) return match.first;
    }
    final future = entries.where((e) => e.status == ExamStatus.upcoming || e.status == ExamStatus.later).toList()
      ..sort((a, b) => a.window.first.compareTo(b.window.first));
    return future.isEmpty ? null : future.first;
  }
}
