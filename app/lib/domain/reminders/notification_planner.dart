import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

enum NotificationKind {
  /// Der empfohlene Zeitraum einer Untersuchung beginnt.
  examWindowOpens,

  /// Noch eine Woche im empfohlenen Zeitraum (ohne Termin).
  examWindowEndsSoon,

  /// Vorabend eines eingetragenen Termins.
  examAppointmentEve,

  /// Die nächste Impfung ist laut Impfkalender ab heute empfohlen.
  vaccinationRecommended,

  /// Vorabend eines eingetragenen Impftermins.
  vaccinationAppointmentEve,
}

/// Wohin das Antippen einer Erinnerung führt.
sealed class NotificationTarget {
  const new(this.childId);

  final String childId;
}

class ExamTarget extends NotificationTarget {
  const new(super.childId, this.examId);

  final String examId;
}

class VaccinationsTarget extends NotificationTarget {
  const new(super.childId);
}

/// Alles, was der Planer über ein Kind wissen muss.
class ChildReminderInput {
  const new({
    required this.childId,
    required this.firstName,
    required this.schedule,
    this.plannedTimes = const {},
    this.vaccinations = const [],
    this.vaccinationVisits = const [],
    this.vaccinationHistory = false,
    this.vaccinationsEnabled = true,
  });

  final String childId;
  final String firstName;
  final List<ScheduleEntry> schedule;

  /// Uhrzeit eingetragener Termine (`'HH:mm'`) je Untersuchung.
  final Map<String, String?> plannedTimes;
  final List<SeriesStatus> vaccinations;

  /// Eingetragene Impftermine.
  final List<VaccinationVisit> vaccinationVisits;

  /// Bisherige Impfungen sind eingetragen (sonst keine Hinweise auf Folgeimpfungen).
  final bool vaccinationHistory;
  final bool vaccinationsEnabled;
}

class PlannedNotification {
  const new({
    required this.id,
    required this.kind,
    required this.target,
    required this.childName,
    required this.subject,
    required this.fireAt,
    this.appointmentTime,
  });

  /// Stabil über Neuplanungen hinweg (abhängig von Art, Kind und Untersuchung/Impfung).
  final int id;
  final NotificationKind kind;
  final NotificationTarget target;
  final String childName;

  /// „U5“, „U5 + Impfungen“, „Impfungen“ bzw. „6-fach · 2. Impfung“.
  final String subject;

  /// Ortszeit.
  final DateTime fireAt;
  final String? appointmentTime;
}

/// Plant lokale Erinnerungen für alle Kinder – reine Fachlogik ohne Plattform.
///
/// Texte und Regeln sind bewusst neutral: Hinweise auf den empfohlenen
/// Zeitraum und eingetragene Termine, nie „überfällig“.
class NotificationPlanner {
  const new({this.maxPending = 60, this.morningHour = 9, this.eveningHour = 18});

  /// iOS erlaubt 64 ausstehende Benachrichtigungen; spätere plant die App beim
  /// nächsten Öffnen nach.
  final int maxPending;
  final int morningHour;
  final int eveningHour;

  /// Kürzere Zeitfenster bekommen keine „endet in einer Woche“-Erinnerung.
  static const _minWindowForEndReminder = 14;

  List<PlannedNotification> plan(List<ChildReminderInput> children, {required DateTime now}) {
    final today = dateOnly(now);
    final all = <PlannedNotification>[];
    for (final child in children) {
      all
        ..addAll(_exams(child, today))
        ..addAll(_vaccinations(child, today));
    }
    final future = all.where((n) => n.fireAt.isAfter(now.add(const Duration(minutes: 1)))).toList()
      ..sort((a, b) => a.fireAt.compareTo(b.fireAt));
    return _uniqueIds(future.take(maxPending).toList());
  }

  /// Künftige Impftermine mit noch offenen Dosen (leer, wenn Impfungen aus sind).
  static List<VaccinationVisit> _openVisits(ChildReminderInput child, DateTime today) => [
    if (child.vaccinationsEnabled)
      for (final v in child.vaccinationVisits)
        if (!dateOnly(v.date).isBefore(today) && v.pending(child.vaccinations).isNotEmpty) v,
  ];

  Iterable<PlannedNotification> _exams(ChildReminderInput child, DateTime today) sync* {
    final visitDays = {for (final v in _openVisits(child, today)) dateOnly(v.date)};
    for (final e in child.schedule) {
      final def = e.definition;
      // Neugeborenen-Screenings laufen in der Geburtsklinik – keine Erinnerungen.
      if (def.isScreening) continue;
      if (e.status == ExamStatus.done || e.status == ExamStatus.declined || e.status == ExamStatus.missed) continue;
      final target = ExamTarget(child.childId, def.id);
      final planned = e.progress.plannedDate == null ? null : dateOnly(e.progress.plannedDate!);
      final upcomingAppointment = planned != null && !planned.isBefore(today);
      PlannedNotification at(NotificationKind kind, DateTime fireAt, {String? time, String? subject}) =>
          PlannedNotification(
            id: stableId(kind, child.childId, def.id),
            kind: kind,
            target: target,
            childName: child.firstName,
            subject: subject ?? def.title,
            fireAt: fireAt,
            appointmentTime: time,
          );

      if (upcomingAppointment) {
        yield at(
          NotificationKind.examAppointmentEve,
          _local(addDays(planned, -1), eveningHour),
          time: child.plannedTimes[def.id],
          // Impfungen am selben Tag: ein Weg in die Praxis, eine Erinnerung für beides.
          subject: def.allowsVaccination && visitDays.contains(planned) ? VaccinationTexts.withExam(def.title) : null,
        );
        continue;
      }
      yield at(NotificationKind.examWindowOpens, _local(e.window.first, morningHour));
      if (daysBetween(e.window.first, e.window.last) >= _minWindowForEndReminder) {
        yield at(NotificationKind.examWindowEndsSoon, _local(addDays(e.window.last, -7), morningHour));
      }
    }
  }

  Iterable<PlannedNotification> _vaccinations(ChildReminderInput child, DateTime today) sync* {
    if (!child.vaccinationsEnabled) return;
    final visits = _openVisits(child, today);
    // Tage mit Kinderarzt-Termin – dort erinnert schon die Untersuchung („U5 + Impfungen“).
    final examDays = {
      for (final e in child.schedule)
        if (e.definition.allowsVaccination && e.status == ExamStatus.planned && e.progress.plannedDate != null)
          dateOnly(e.progress.plannedDate!),
    };
    for (final v in visits) {
      final day = dateOnly(v.date);
      if (examDays.contains(day)) continue;
      yield PlannedNotification(
        id: stableId(NotificationKind.vaccinationAppointmentEve, child.childId, v.id),
        kind: NotificationKind.vaccinationAppointmentEve,
        target: VaccinationsTarget(child.childId),
        childName: child.firstName,
        subject: VaccinationTexts.word(v.pending(child.vaccinations).length),
        fireAt: _local(addDays(day, -1), eveningHour),
        appointmentTime: v.time,
      );
    }
    // Für Dosen mit Termin keine „ab heute empfohlen“-Erinnerung.
    final planned = {for (final v in visits) ...v.doses};
    for (final s in child.vaccinations) {
      if (!isAgendaRelevant(s, hasHistory: child.vaccinationHistory)) continue;
      final next = s.next!;
      final from = next.from!;
      if (planned.contains(DoseKey(s.series.id, next.number))) continue;
      yield PlannedNotification(
        id: stableId(NotificationKind.vaccinationRecommended, child.childId, s.series.id, next.number),
        kind: NotificationKind.vaccinationRecommended,
        target: VaccinationsTarget(child.childId),
        childName: child.firstName,
        subject: VaccinationTexts.reminderTitle(s),
        fireAt: _local(from, morningHour),
      );
    }
  }

  /// Kalendertag (UTC-Mitternacht) → Uhrzeit in Ortszeit.
  static DateTime _local(DateTime day, int hour) => DateTime(day.year, day.month, day.day, hour);

  /// FNV-1a (32 Bit, positiv) – stabil über App-Starts und Plattformen.
  static int stableId(NotificationKind kind, String childId, String subject, [int? dose]) =>
      stableHash('${kind.name}|$childId|$subject|${dose ?? ''}');

  static int stableHash(String text) {
    var hash = 0x811c9dc5;
    for (final unit in text.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

  /// Kollisionen deterministisch auflösen (in Reihenfolge der Zeitpunkte).
  static List<PlannedNotification> _uniqueIds(List<PlannedNotification> list) {
    final used = <int>{};
    return [
      for (final n in list)
        () {
          var id = n.id;
          while (!used.add(id)) {
            id = (id + 1) & 0x7fffffff;
          }
          return id == n.id
              ? n
              : PlannedNotification(
                  id: id,
                  kind: n.kind,
                  target: n.target,
                  childName: n.childName,
                  subject: n.subject,
                  fireAt: n.fireAt,
                  appointmentTime: n.appointmentTime,
                );
        }(),
    ];
  }
}
