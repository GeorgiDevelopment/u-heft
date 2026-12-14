import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/calendar/calendar_export.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/calendar/ics.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/examination/application/quick_result.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/examination/presentation/skip_exam.dart';

/// Termin eintragen oder ändern – empfohlener Zeitraum markiert, jeder Tag ab Geburt wählbar (auch ein schon
/// vergangener Termin), immer mit Uhrzeit. Im selben Sheet lässt sich der Termin entfernen und die Untersuchung
/// auslassen.
Future<void> planAppointment(BuildContext context, WidgetRef ref, Child child, ScheduleEntry entry) async {
  final exam = (ref.read(examinationsProvider(child.id)).value ?? const <Examination>[])
      .where((e) => e.examId == entry.definition.id)
      .firstOrNull;
  final result = await showAppointmentSheet(
    context,
    ref,
    title: 'Termin ${entry.definition.title}',
    recommended: entry.window,
    possible: entry.tolerance,
    initialDate: entry.progress.plannedDate,
    initialTime: exam?.plannedTime,
    first: child.birthDate,
    allowSkip: true,
    allowRemove: entry.progress.plannedDate != null,
  );
  if (!context.mounted) return;
  switch (result) {
    case null:
      return;
    case AppointmentSkipped():
      await skipExam(context, ref, child, entry.definition);
    case AppointmentRemoved():
      final quick = ref.read(quickResultProvider);
      final previous = await quick.removeAppointment(childId: child.id, def: entry.definition);
      if (!context.mounted) return;
      showSnack(
        context,
        'Termin ${entry.definition.title} entfernt',
        action: SnackBarAction(label: 'Rückgängig', onPressed: () => quick.undo(previous)),
      );
    case AppointmentPicked(:final date, :final time):
      await ref.read(examinationsRepositoryProvider).planAppointment(child.id, entry.definition.id, date, time: time);
      if (!context.mounted) return;
      showSnack(
        context,
        date.isBefore(entry.today)
            ? 'Termin gespeichert – trag jetzt das Ergebnis ein.'
            // Nach der Toleranzgrenze trotzdem möglich, etwa als Selbstzahler.
            : date.isAfter(entry.tolerance.last)
            ? 'Termin gespeichert – liegt nach dem ${formatDate(entry.tolerance.last)}, ggf. als Selbstzahlerleistung.'
            : entry.window.contains(date)
            ? 'Termin am ${formatDate(date)} gespeichert.'
            : 'Termin gespeichert – liegt außerhalb des empfohlenen Zeitraums.',
      );
  }
}

/// Übergibt den Termin an die Kalender-App (keine Daten verlassen das Gerät).
Future<void> addToCalendar(BuildContext context, Child child, ScheduleEntry entry, Examination exam) async {
  final date = exam.plannedDate;
  if (date == null) return;
  final added = await addEventToCalendar(
    context,
    CalendarEvent(
      title: '${entry.definition.title} – ${child.firstName}',
      description: entry.definition.inBooklet
          ? 'Früherkennungsuntersuchung ${entry.definition.title} (${entry.definition.periodLabel}). '
                'Gelbes Heft und Impfpass mitnehmen.'
          : 'Jugendgesundheitsuntersuchung ${entry.definition.title} (${entry.definition.periodLabel}). '
                'Versichertenkarte und Impfpass mitnehmen.',
      location: exam.practiceName,
      start: appointmentStart(date, exam.plannedTime),
      duration: const Duration(hours: 1),
    ),
  );
  if (!added && context.mounted) showSnack(context, calendarUnavailable);
}
