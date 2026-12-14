import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_appointment.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_group_sheet.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_series_sheet.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_style.dart';
import 'package:uheft/features/vaccination/presentation/widgets/vaccination_entries_section.dart';

/// Impfungen nach Terminen: nächster Impftermin, Demnächst, Später, Erledigt, Ausgelassen.
/// Impfungen am selben Tag stehen zusammen – ein Termin erscheint nur einmal.
class VaccinationTimelineView extends ConsumerWidget {
  const new({required this.child, super.key});

  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final series = ref.watch(vaccinationStatusProvider);
    final visitList = ref.watch(vaccinationVisitsListProvider);
    final entries = ref.watch(vaccinationsProvider(child.id)).value ?? const <Vaccination>[];
    final open = ref.watch(vaccinationGroupsProvider).where((g) => g.kind != VaccinationGroupKind.done).toList();
    // Hervorgehoben: der nächste Termin, sonst das, was jetzt empfohlen ist.
    final highlight =
        open.where((g) => g.kind == VaccinationGroupKind.planned).firstOrNull ??
        open.where((g) => g.status.isActionable).firstOrNull;
    final rest = open.where((g) => g != highlight);
    final soon = rest.where((g) => g.kind == VaccinationGroupKind.planned || g.status != DoseStatus.later).toList();
    final later = rest.where((g) => g.kind == VaccinationGroupKind.open && g.status == DoseStatus.later).toList();
    final skipped = series.where((s) => s.isRelevant && s.skipped && !s.complete).toList();
    final visits = {
      for (final v in visitList)
        for (final k in v.doses) k: v,
    };
    Future<void> openGroup(VaccinationGroup g) => showVaccinationGroupSheet(context, ref, child, g, today: today);

    if (highlight == null && soon.isEmpty && later.isEmpty && entries.isEmpty && skipped.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: Gap.xl),
        child: Text(VaccinationTexts.emptyHint, style: Theme.of(context).textTheme.bodyLarge),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (highlight != null) ...[
          const SizedBox(height: Gap.s),
          _HighlightCard(child: child, group: highlight, today: today, onTap: () => openGroup(highlight)),
        ],
        if (soon.isNotEmpty) ...[const SectionTitle(VaccinationTexts.soon), _GroupList(groups: soon, onTap: openGroup)],
        if (later.isNotEmpty) ...[
          const SectionTitle(VaccinationTexts.later),
          _GroupList(groups: later, onTap: openGroup, muted: true),
        ],
        VaccinationEntriesSection(entries: entries),
        if (skipped.isNotEmpty) ...[
          const SectionTitle(VaccinationTexts.skipped),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final s in skipped)
                  ListTile(
                    textColor: Theme.of(context).colorScheme.onSurfaceVariant,
                    leading: const Icon(Icons.do_not_disturb_on_outlined),
                    title: Text(s.series.title),
                    subtitle: const Text(VaccinationTexts.skipped),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => showVaccinationSeriesSheet(context, ref, child, s, visits),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Wann – Termin oder Stand der wichtigsten Dosis.
String _when(VaccinationGroup g) {
  final visit = g.visit;
  if (visit != null) return VaccinationTexts.appointment(visit.date, visit.time);
  return VaccinationTexts.status(g.doses.firstWhere((d) => d.dose.status == g.status).dose);
}

/// Nächster Impftermin bzw. jetzt Empfohlenes – wie die Karte auf der Startseite.
class _HighlightCard extends ConsumerWidget {
  const new({required this.child, required this.group, required this.today, required this.onTap});

  final Child child;
  final VaccinationGroup group;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final on = t.colorScheme.onPrimaryContainer;
    final visit = group.visit;
    final style = visit == null
        ? vaccinationStyle(group.status, t.colorScheme)
        : (icon: Icons.event_available_rounded, color: on);
    return AppCard(
      tone: CardTone.accent,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            visit == null ? VaccinationTexts.chip(group.status) : VaccinationTexts.nextAppointment,
            style: t.textTheme.labelLarge?.copyWith(color: on),
          ),
          const SizedBox(height: Gap.xs),
          Row(
            children: [
              Icon(style.icon, color: on),
              const SizedBox(width: Gap.s),
              Expanded(
                child: Text(
                  visit == null
                      ? VaccinationTexts.agendaTitle(group.doses)
                      : formatAppointment(visit.date, visit.time, long: true),
                  style: t.textTheme.titleMedium?.copyWith(color: on),
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xs),
          // Mehrere Dosen heißen nur „Impfungen“ – welche, steht darunter.
          if (visit != null || group.doses.length > 1)
            Text(VaccinationTexts.doseList(group.doses), style: t.textTheme.bodyLarge?.copyWith(color: on)),
          if (visit == null) Text(_when(group), style: t.textTheme.bodyLarge?.copyWith(color: on)),
          const SizedBox(height: Gap.m),
          if (visit == null)
            FilledButton.icon(
              onPressed: () => planVaccinationAppointment(context, ref, child, group.doses),
              icon: const Icon(Icons.edit_calendar_rounded),
              label: const Text('Termin eintragen'),
            )
          else if (visit.isDue(today))
            VaccinationResultBar(child: child, visit: visit, doses: group.doses, onColor: on)
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: on),
              onPressed: () => addVaccinationToCalendar(context, child, visit, group.doses),
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('In Kalender übernehmen'),
            ),
        ],
      ),
    );
  }
}

/// Gruppen als kompakte Zeilen: wann oben, was darunter; Status nur bei Handlungsbedarf.
class _GroupList extends StatelessWidget {
  const new({required this.groups, required this.onTap, this.muted = false});

  final List<VaccinationGroup> groups;
  final ValueChanged<VaccinationGroup> onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final g in groups)
            ListTile(
              textColor: muted ? scheme.onSurfaceVariant : null,
              leading: g.visit != null
                  ? Icon(Icons.event_available_rounded, color: StatusStyle.of(ExamStatus.planned, scheme).color)
                  : Icon(vaccinationStyle(g.status, scheme).icon, color: vaccinationStyle(g.status, scheme).color),
              title: Text(_when(g)),
              subtitle: Text(VaccinationTexts.doseList(g.doses)),
              trailing: g.visit == null && g.status.isActionable
                  ? VaccinationStatusChip(g.status)
                  : const Icon(Icons.chevron_right_rounded),
              onTap: () => onTap(g),
            ),
        ],
      ),
    );
  }
}
