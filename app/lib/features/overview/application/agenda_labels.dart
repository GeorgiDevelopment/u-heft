import 'package:uheft/domain/agenda/agenda.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

/// Termin, Zeitraum oder Status in einer Zeile.
String agendaWhen(AgendaItem item) {
  final a = item.appointment;
  if (a != null) {
    final when = formatAppointment(a, item.appointmentTime);
    return item.needsResult ? 'Termin war am $when' : 'Termin am $when';
  }
  return switch (item) {
    ExamAgendaItem(:final entry) => switch (entry.status) {
      ExamStatus.overdue => 'noch bis ${formatDate(entry.tolerance.last)} möglich',
      ExamStatus.declined => 'Ausgelassen – noch bis ${formatDate(entry.tolerance.last)} möglich',
      ExamStatus.due => 'bis ${formatDate(entry.window.last)}',
      _ => 'ab ${formatDate(entry.window.first)}',
    },
    VaccinationAgendaItem(:final doses) =>
      item.needsAttention ? VaccinationTexts.status(doses.first.dose) : 'ab ${formatDate(item.start)}',
  };
}

String agendaTitle(AgendaItem item) => switch (item) {
  ExamAgendaItem(:final entry) => entry.definition.title,
  VaccinationAgendaItem(:final doses) => VaccinationTexts.agendaTitle(doses),
};

/// Bleibt für denselben Eintrag gleich, auch wenn sich die Reihenfolge ändert (für Widget-Keys).
String agendaKey(AgendaItem item) => switch (item) {
  ExamAgendaItem(:final entry) => 'exam-${entry.definition.id}',
  VaccinationAgendaItem(:final doses, :final visit) =>
    visit != null ? 'visit-${visit.id}' : 'doses-${doses.map((d) => '${d.key.seriesId}:${d.key.number}').join(',')}',
};
