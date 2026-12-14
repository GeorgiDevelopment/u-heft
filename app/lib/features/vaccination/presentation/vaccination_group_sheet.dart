import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_appointment.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_style.dart';

enum _Action { plan, record, calendar, asPlanned, cancel, skip, open }

/// Gewählte Aktion; bei [_Action.skip] mit der Serie, bei [_Action.open] mit der erledigten Dosis.
typedef _Choice = ({_Action action, SeriesStatus? series, DoseState? dose});

/// Details einer Impf-Gruppe aus der Zeitleiste. Die Aktion läuft danach mit
/// [context]/[ref] des Aufrufers – das Sheet ist dann schon geschlossen.
Future<void> showVaccinationGroupSheet(
  BuildContext context,
  WidgetRef ref,
  Child child,
  VaccinationGroup group, {
  required DateTime today,
}) async {
  final choice = await showAppSheet<_Choice>(
    context,
    builder: (_) => _GroupSheet(child: child, group: group, today: today),
  );
  if (choice == null || !context.mounted) return;
  final visit = group.visit;
  switch (choice.action) {
    case _Action.plan:
      await planVaccinationAppointment(context, ref, child, group.doses, existing: visit);
    case _Action.record:
      // Nach einem Termin: dessen Datum, und der Termin ist damit erledigt.
      final done = (visit?.isDue(today) ?? false) ? visit : null;
      await context.push(
        Routes.vaccinationNew(
          vaccines: {for (final d in group.doses) d.series.series.vaccine.id},
          date: done?.date,
          visitId: done?.id,
        ),
      );
    case _Action.calendar:
      await addVaccinationToCalendar(context, child, visit!, group.doses);
    case _Action.asPlanned:
      await completeVisitAsPlanned(context, ref, child, visit!, group.doses);
    case _Action.cancel:
      await cancelVisit(context, ref, child, visit!);
    case _Action.open:
      final entry = ref.read(doseEntryProvider((choice.series!.series, choice.dose!.date!)));
      if (entry != null) await context.push(Routes.vaccinationEdit(entry.id));
    case _Action.skip:
      final series = choice.series!;
      await setVaccinationSkipped(ref, child.id, series.series.id, skipped: true);
      if (context.mounted) {
        showSnack(
          context,
          '${series.series.title}: ausgelassen',
          action: SnackBarAction(
            label: 'Rückgängig',
            onPressed: () => setVaccinationSkipped(ref, child.id, series.series.id, skipped: false),
          ),
        );
      }
  }
}

class _GroupSheet extends StatelessWidget {
  const new({required this.child, required this.group, required this.today});

  final Child child;
  final VaccinationGroup group;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final visit = group.visit;
    final past = visit?.isDue(today) ?? false;
    void pick(_Action a, [SeriesStatus? series, DoseState? dose]) =>
        Navigator.pop(context, (action: a, series: series, dose: dose));
    return AppSheetBody(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(VaccinationTexts.groupTitle(group, child.birthDate), style: t.textTheme.titleLarge),
          if (visit != null) Text(VaccinationTexts.appointment(visit.date, visit.time), style: t.textTheme.bodyLarge),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final d in group.doses)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                vaccinationStyle(d.dose.status, t.colorScheme).icon,
                color: vaccinationStyle(d.dose.status, t.colorScheme).color,
              ),
              title: Text(VaccinationTexts.agendaTitle([d])),
              subtitle: Text(VaccinationTexts.status(d.dose)),
              trailing: group.kind == VaccinationGroupKind.open
                  ? TextButton(onPressed: () => pick(_Action.skip, d.series), child: const Text('Auslassen'))
                  : d.dose.status == DoseStatus.done
                  ? const Icon(Icons.chevron_right_rounded)
                  : null,
              onTap: d.dose.status == DoseStatus.done ? () => pick(_Action.open, d.series, d.dose) : null,
            ),
          const SizedBox(height: 8),
          if (past) ...[
            FilledButton.icon(
              onPressed: () => pick(_Action.asPlanned),
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text(VaccinationTexts.completedAsPlanned),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton.icon(
                  onPressed: () => pick(_Action.plan),
                  icon: const Icon(Icons.edit_calendar_rounded),
                  label: const Text(VaccinationTexts.reschedule),
                ),
                TextButton.icon(
                  onPressed: () => pick(_Action.record),
                  icon: const Icon(Icons.vaccines_outlined),
                  label: const Text(VaccinationTexts.recordSingle),
                ),
                TextButton.icon(
                  onPressed: () => pick(_Action.cancel),
                  icon: const Icon(Icons.event_busy_rounded),
                  label: const Text(VaccinationTexts.cancelled),
                ),
              ],
            ),
          ] else if (group.kind != VaccinationGroupKind.done) ...[
            FilledButton.icon(
              onPressed: () => pick(_Action.plan),
              icon: const Icon(Icons.edit_calendar_rounded),
              label: Text(visit == null ? 'Termin eintragen' : 'Termin ändern'),
            ),
            if (visit != null)
              TextButton.icon(
                onPressed: () => pick(_Action.calendar),
                icon: const Icon(Icons.calendar_month_rounded),
                label: const Text('In Kalender übernehmen'),
              )
            else
              TextButton.icon(
                onPressed: () => pick(_Action.record),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Schon geimpft? Eintragen'),
              ),
          ],
        ],
      ),
    );
  }
}
