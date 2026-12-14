import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/calendar/calendar_export.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/agenda/agenda.dart';
import 'package:uheft/domain/calendar/ics.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/vaccination/application/vaccination_visits.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';

/// Termin für [doses] eintragen oder ([existing]) ändern. Liegt ein
/// U-Termin in der Nähe, lässt er sich mit einem Tipp übernehmen.
Future<void> planVaccinationAppointment(
  BuildContext context,
  WidgetRef ref,
  Child child,
  List<SeriesDose> doses, {
  VaccinationVisit? existing,
}) async {
  final today = ref.read(todayProvider);
  final exams = ref.read(examinationsProvider(child.id)).value ?? const <Examination>[];
  final nearby = examsNearDoses(ref.read(scheduleProvider), doses, today);
  DateTime? date;
  String? time;
  if (nearby.isNotEmpty) {
    final picked = await showAppSheet<ScheduleEntry?>(
      context,
      builder: (c) => AppSheetBody(
        edgeToEdge: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final e in nearby)
              ListTile(
                leading: const Icon(Icons.event_available_rounded),
                title: Text(VaccinationTexts.togetherWith(e.definition)),
                subtitle: Text(_examTime(e, exams)),
                onTap: () => Navigator.pop(c, e),
              ),
            ListTile(
              leading: const Icon(Icons.edit_calendar_rounded),
              title: const Text('Anderes Datum wählen'),
              onTap: () => Navigator.pop(c),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    if (picked != null) {
      date = picked.progress.plannedDate;
      time = exams.where((x) => x.examId == picked.definition.id).firstOrNull?.plannedTime;
    }
  }
  if (date == null) {
    // Nachholbares ist nicht mehr „empfohlen“, sondern nur noch möglich.
    final catchUp = doses.any((d) => d.dose.status == DoseStatus.catchUp);
    final window = commonDoseWindow(doses);
    final choice = await showAppointmentSheet(
      context,
      ref,
      title: VaccinationTexts.appointmentTitle(doses.length),
      recommended: catchUp ? null : window,
      possible: catchUp ? window : null,
      initialDate: existing?.date,
      initialTime: existing?.time,
      first: child.birthDate,
      allowRemove: existing != null,
    );
    if (!context.mounted) return;
    if (choice is AppointmentRemoved) return await cancelVisit(context, ref, child, existing!);
    if (choice is! AppointmentPicked) return;
    (date, time) = (choice.date, choice.time);
  }
  await ref
      .read(vaccinationsRepositoryProvider)
      .saveAppointment(
        id: existing?.id,
        childId: child.id,
        date: date,
        time: time,
        // Beim Ändern bleiben auch schon erledigte Dosen des Termins erhalten.
        doses: {...?existing?.doses, ...doses.map((d) => d.key)},
      );
  if (context.mounted) showSnack(context, '${VaccinationTexts.appointmentSaved}: ${formatDate(date)}');
}

String _examTime(ScheduleEntry e, List<Examination> exams) {
  final time = exams.where((x) => x.examId == e.definition.id).firstOrNull?.plannedTime;
  return formatAppointment(e.progress.plannedDate!, time);
}

/// Übergibt den Impftermin an die Kalender-App (keine Daten verlassen das Gerät).
Future<void> addVaccinationToCalendar(
  BuildContext context,
  Child child,
  VaccinationVisit visit,
  List<SeriesDose> doses,
) async {
  final added = await addEventToCalendar(
    context,
    CalendarEvent(
      title: VaccinationTexts.calendarTitle(doses.length, child.firstName),
      description: '${VaccinationTexts.doseList(doses)}. ${VaccinationTexts.calendarDescription}',
      start: appointmentStart(visit.date, visit.time),
      duration: const Duration(minutes: 30),
    ),
  );
  if (!added && context.mounted) showSnack(context, calendarUnavailable);
}

/// „Wie geplant geimpft“: Impfungen eintragen, Termin erledigt.
Future<void> completeVisitAsPlanned(
  BuildContext context,
  WidgetRef ref,
  Child child,
  VaccinationVisit visit,
  List<SeriesDose> doses,
) async {
  await ref.read(vaccinationVisitsProvider).completeAsPlanned(childId: child.id, visit: visit, doses: doses);
  if (context.mounted) showSnack(context, VaccinationTexts.performed(doses.length, visit.date));
}

/// Termin fällt weg (z. B. abgesagt) – mit „Rückgängig“.
Future<void> cancelVisit(BuildContext context, WidgetRef ref, Child child, VaccinationVisit visit) async {
  final repo = ref.read(vaccinationsRepositoryProvider);
  await ref.read(vaccinationVisitsProvider).remove(visit.id);
  if (!context.mounted) return;
  showSnack(
    context,
    VaccinationTexts.appointmentRemoved,
    action: SnackBarAction(
      label: 'Rückgängig',
      onPressed: () => repo.saveAppointment(childId: child.id, date: visit.date, time: visit.time, doses: visit.doses),
    ),
  );
}

/// Nach dem Impftermin: „Wie geplant geimpft“, sonst verschieben, einzeln
/// eintragen oder Termin entfällt.
class VaccinationResultBar extends ConsumerWidget {
  const new({required this.child, required this.visit, required this.doses, super.key, this.onColor});

  final Child child;
  final VaccinationVisit visit;
  final List<SeriesDose> doses;
  final Color? onColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final text = onColor == null ? null : TextButton.styleFrom(foregroundColor: onColor);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(VaccinationTexts.resultQuestion(visit.date), style: t.textTheme.titleSmall?.copyWith(color: onColor)),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => completeVisitAsPlanned(context, ref, child, visit, doses),
          icon: const Icon(Icons.check_circle_rounded),
          label: const Text(VaccinationTexts.completedAsPlanned),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton.icon(
              style: text,
              onPressed: () => planVaccinationAppointment(context, ref, child, doses, existing: visit),
              icon: const Icon(Icons.edit_calendar_rounded),
              label: const Text(VaccinationTexts.reschedule),
            ),
            TextButton.icon(
              style: text,
              onPressed: () => context.push(
                Routes.vaccinationNew(
                  vaccines: {for (final d in doses) d.series.series.vaccine.id},
                  date: visit.date,
                  visitId: visit.id,
                ),
              ),
              icon: const Icon(Icons.vaccines_outlined),
              label: const Text(VaccinationTexts.recordSingle),
            ),
            TextButton.icon(
              style: text,
              onPressed: () => cancelVisit(context, ref, child, visit),
              icon: const Icon(Icons.event_busy_rounded),
              label: const Text(VaccinationTexts.cancelled),
            ),
          ],
        ),
      ],
    );
  }
}
