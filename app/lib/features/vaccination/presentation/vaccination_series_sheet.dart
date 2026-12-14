import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_appointment.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_style.dart';

/// Was im Sheet gewählt wurde – ausgeführt wird es danach beim Aufrufer.
sealed class _Action {
  const new();
}

class _Plan extends _Action {
  const new(this.dose, this.visit);

  final DoseState dose;
  final VaccinationVisit? visit;
}

class _Calendar extends _Action {
  const new(this.dose, this.visit);

  final DoseState dose;
  final VaccinationVisit visit;
}

class _Record extends _Action {
  const new();
}

/// Erledigte Dosis: zugehörigen Eintrag öffnen.
class _Open extends _Action {
  const new(this.dose);

  final DoseState dose;
}

class _Skip extends _Action {
  const new({required this.skip});

  final bool skip;
}

/// Details einer Impfserie: jede Dosis mit Stand und eigenem Termin.
/// [visits]: eingetragene Impftermine je Dosis.
Future<void> showVaccinationSeriesSheet(
  BuildContext context,
  WidgetRef ref,
  Child child,
  SeriesStatus series,
  Map<DoseKey, VaccinationVisit> visits,
) async {
  final action = await showAppSheet<_Action>(
    context,
    builder: (_) => _SeriesSheet(series: series, visits: visits),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Plan(:final dose, :final visit):
      await planVaccinationAppointment(context, ref, child, [(series: series, dose: dose)], existing: visit);
    case _Calendar(:final dose, :final visit):
      await addVaccinationToCalendar(context, child, visit, [(series: series, dose: dose)]);
    case _Open(:final dose):
      final entry = ref.read(doseEntryProvider((series.series, dose.date!)));
      if (entry != null) await context.push(Routes.vaccinationEdit(entry.id));
    case _Record():
      await context.push(Routes.vaccinationNew(vaccines: [series.series.vaccine.id]));
    case _Skip(:final skip):
      await setVaccinationSkipped(ref, child.id, series.series.id, skipped: skip);
      if (context.mounted) {
        showSnack(
          context,
          skip ? '${series.series.title}: ausgelassen' : '${series.series.title}: wieder aufgenommen',
          action: SnackBarAction(
            label: 'Rückgängig',
            onPressed: () => setVaccinationSkipped(ref, child.id, series.series.id, skipped: !skip),
          ),
        );
      }
  }
}

class _SeriesSheet extends StatelessWidget {
  const new({required this.series, required this.visits});

  final SeriesStatus series;
  final Map<DoseKey, VaccinationVisit> visits;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = series.series;
    void pick(_Action a) => Navigator.pop(context, a);
    return AppSheetBody(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(s.title, style: t.textTheme.titleLarge)),
              if (s.glossaryKey != null) GlossaryButton(s.glossaryKey!),
            ],
          ),
          if (s.kind == SeriesKind.prophylaxis) Text(VaccinationTexts.prophylaxisLabel, style: t.muted),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (series.skipped)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(VaccinationTexts.skippedHint, style: t.textTheme.bodyMedium),
            ),
          for (final d in series.doses)
            _DoseRow(
              dose: d,
              visit: visits[DoseKey(s.id, d.number)],
              // Ausgelassen: nur der Stand, keine Termine.
              canPlan: !series.skipped,
              onPlan: () => pick(_Plan(d, visits[DoseKey(s.id, d.number)])),
              onCalendar: (v) => pick(_Calendar(d, v)),
              onOpen: () => pick(_Open(d)),
            ),
          if (s.note != null) ...[const SizedBox(height: 8), Text(s.note!, style: t.muted)],
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => pick(const _Record()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Impfung eintragen'),
          ),
          if (!series.complete)
            TextButton.icon(
              onPressed: () => pick(_Skip(skip: !series.skipped)),
              icon: Icon(series.skipped ? Icons.undo_rounded : Icons.do_not_disturb_on_outlined),
              label: Text(series.skipped ? VaccinationTexts.resume : VaccinationTexts.skip),
            ),
        ],
      ),
    );
  }
}

/// Eine Dosis: Stand bzw. Termin, dazu „Termin“ oder „Ändern“.
class _DoseRow extends StatelessWidget {
  const new({
    required this.dose,
    required this.visit,
    required this.canPlan,
    required this.onPlan,
    required this.onCalendar,
    required this.onOpen,
  });

  final DoseState dose;
  final VaccinationVisit? visit;
  final bool canPlan;
  final VoidCallback onPlan;
  final ValueChanged<VaccinationVisit> onCalendar;

  /// Erledigte Dosis antippen: Eintrag öffnen.
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final v = dose.status == DoseStatus.done ? null : visit;
    final style = v != null
        ? (icon: Icons.event_available_rounded, color: StatusStyle.of(ExamStatus.planned, scheme).color)
        : vaccinationStyle(dose.status, scheme);
    final canPlan = this.canPlan && dose.status != DoseStatus.done && dose.status != DoseStatus.closed;
    // Antippen: erledigte Dosis öffnet ihren Eintrag, ein Termin lässt sich ändern.
    final done = dose.status == DoseStatus.done;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(style.icon, color: style.color),
      title: Text(dose.spec.label),
      subtitle: Text(v != null ? VaccinationTexts.appointment(v.date, v.time) : VaccinationTexts.status(dose)),
      onTap: done ? onOpen : (canPlan && v != null ? onPlan : null),
      trailing: done
          ? const Icon(Icons.chevron_right_rounded)
          : !canPlan
          ? null
          : v != null
          ? IconButton(
              tooltip: 'In Kalender übernehmen',
              onPressed: () => onCalendar(v),
              icon: const Icon(Icons.calendar_month_rounded),
            )
          : TextButton(onPressed: onPlan, child: const Text('Termin')),
    );
  }
}
