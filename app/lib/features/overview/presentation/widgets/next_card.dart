import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/agenda/agenda.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/examination/presentation/appointment.dart';
import 'package:uheft/features/examination/presentation/skip_exam.dart';
import 'package:uheft/features/examination/presentation/widgets/quick_result_bar.dart';
import 'package:uheft/features/overview/application/agenda_labels.dart';
import 'package:uheft/features/overview/presentation/widgets/overview_sections.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_appointment.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_group_sheet.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_style.dart';

/// Gruppe für das Detail-Sheet einer Impf-Agenda.
VaccinationGroup vaccinationGroupOf(VaccinationAgendaItem item) => VaccinationGroup(
  kind: item.visit == null ? VaccinationGroupKind.open : VaccinationGroupKind.planned,
  date: item.date,
  doses: item.doses,
  visit: item.visit,
);

/// Was als Nächstes ansteht – Untersuchung, Impfungen oder beides an einem Termin.
/// Antippen eines Eintrags: Untersuchung öffnen bzw. Impfungen im Sheet zeigen.
Future<void> openAgendaItem(BuildContext context, WidgetRef ref, Child child, AgendaItem item) async {
  switch (item) {
    case ExamAgendaItem(:final entry):
      await context.push<void>(Routes.exam(entry.definition.id));
    case final VaccinationAgendaItem v:
      await showVaccinationGroupSheet(context, ref, child, vaccinationGroupOf(v), today: item.today);
  }
}

class NextCard extends ConsumerWidget {
  const new({required this.child, required this.item, super.key, this.position = 0});

  final Child child;
  final AgendaItem item;

  /// Stelle beim Durchwischen; ab 1 steht „Danach“ über der Karte.
  final int position;

  String _headline(ScheduleEntry entry) {
    if (item.needsResult) return 'Ergebnis noch nicht eingetragen';
    return switch (entry.status) {
      ExamStatus.declined => 'Ausgelassen – noch bis ${formatDate(entry.tolerance.last)} möglich',
      ExamStatus.overdue => 'Überfällig – noch bis ${formatDate(entry.tolerance.last)} möglich',
      ExamStatus.due =>
        entry.daysUntilEnd == 0
            ? 'Heute ist der letzte empfohlene Tag'
            : 'Jetzt fällig – noch ${entry.daysUntilEnd + 1} Tage',
      ExamStatus.planned => 'Termin ${relativeDays(entry.progress.plannedDate!.difference(entry.today).inDays)}',
      _ => 'Beginnt ${relativeDays(entry.daysUntilStart)}',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final item = this.item;
    // Ausgelassenes grau statt hervorgehoben.
    final on = item.skipped ? t.colorScheme.onSurfaceVariant : t.colorScheme.onPrimaryContainer;
    final a = item.appointment;
    final (IconData statusIcon, Color statusColor, String status) = switch (item) {
      ExamAgendaItem(:final entry) => (
        StatusStyle.of(entry.status, t.colorScheme).icon,
        StatusStyle.of(entry.status, t.colorScheme).color,
        _headline(entry),
      ),
      // Mit Termin wie ein geplanter Termin, sonst nach Stand der Impfung.
      VaccinationAgendaItem(:final doses) when a != null => (
        StatusStyle.of(ExamStatus.planned, t.colorScheme).icon,
        StatusStyle.of(ExamStatus.planned, t.colorScheme).color,
        item.needsResult
            ? VaccinationTexts.notRecorded(doses.length)
            : 'Termin ${relativeDays(a.difference(item.today).inDays)}',
      ),
      VaccinationAgendaItem(:final doses) => (
        vaccinationStyle(doses.first.dose.status, t.colorScheme).icon,
        vaccinationStyle(doses.first.dose.status, t.colorScheme).color,
        VaccinationTexts.status(doses.first.dose),
      ),
    };
    final period = switch (item) {
      ExamAgendaItem(:final entry) => entry.definition.periodLabel,
      VaccinationAgendaItem() => null,
    };
    // Termin antippen = Termin ändern (kein eigener Button nötig).
    Future<void> plan() => switch (item) {
      ExamAgendaItem(:final entry) => planAppointment(context, ref, child, entry),
      VaccinationAgendaItem(:final doses, :final visit) => planVaccinationAppointment(
        context,
        ref,
        child,
        doses,
        existing: visit,
      ),
    };
    return AppCard(
      tone: item.skipped ? CardTone.normal : CardTone.accent,
      onTap: () => openAgendaItem(context, ref, child, item),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.skipped
                ? 'Ausgelassen'
                : item is VaccinationAgendaItem && item.sameDayExam != null
                ? VaccinationTexts.sameDay
                : position > 0
                ? 'Danach'
                : a != null && !item.needsResult
                ? 'Nächster Termin'
                : 'Steht als Nächstes an',
            style: t.textTheme.labelLarge?.copyWith(color: on),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: agendaTitle(item),
                  style: t.textTheme.headlineMedium?.copyWith(color: on),
                ),
                if (period != null)
                  TextSpan(
                    text: '  $period',
                    style: t.textTheme.titleMedium?.copyWith(color: on),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Impfungen ohne Termin: Zeitraum steht schon in der Statuszeile.
          if (a != null)
            _Line(
              icon: Icons.event_rounded,
              text: formatAppointment(a, item.appointmentTime, long: true),
              color: on,
              onTap: plan,
              tooltip: 'Termin ändern',
            )
          else if (item is ExamAgendaItem)
            _Line(icon: Icons.date_range_rounded, text: formatRange(item.entry.window), color: on),
          // Bei einer einzelnen Dosis steht alles schon im Titel.
          if (item case VaccinationAgendaItem(:final doses) when doses.length > 1)
            _Line(icon: Icons.vaccines_outlined, text: VaccinationTexts.doseList(doses), color: on),
          if (item case VaccinationAgendaItem(:final sameDayExam?))
            _Line(icon: Icons.event_available_rounded, text: VaccinationTexts.togetherWith(sameDayExam), color: on),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Gap.m, vertical: Gap.s),
            decoration: BoxDecoration(color: t.colorScheme.surface, borderRadius: AppRadius.control),
            child: Row(
              children: [
                Icon(statusIcon, color: statusColor, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(status, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.onSurface)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._actions(context, ref, on),
        ],
      ),
    );
  }

  List<Widget> _actions(BuildContext context, WidgetRef ref, Color on) {
    final item = this.item;
    switch (item) {
      case ExamAgendaItem(:final entry) when item.skipped:
        return [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.primary),
            onPressed: () => resumeExam(context, ref, child, entry.definition),
            icon: const Icon(Icons.undo_rounded),
            label: const Text('Zurückholen'),
          ),
        ];
      case ExamAgendaItem(:final entry):
        final exams = ref.watch(examinationsProvider(child.id)).value ?? const <Examination>[];
        final exam = exams.where((e) => e.examId == entry.definition.id).firstOrNull;
        return [
          if (item.appointmentReached)
            QuickResultBar(child: child, def: entry.definition, date: item.appointment!, onColor: on)
          else if (exam?.plannedDate == null)
            FilledButton.icon(
              onPressed: () => planAppointment(context, ref, child, entry),
              icon: const Icon(Icons.edit_calendar_rounded),
              label: const Text('Termin eintragen'),
            )
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: on),
              onPressed: () => addToCalendar(context, child, entry, exam!),
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('In Kalender übernehmen'),
            ),
          const SizedBox(height: Gap.xs),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: QuestionsLink(child: child, examId: entry.definition.id),
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: on),
                onPressed: () => skipExam(context, ref, child, entry.definition),
                icon: const Icon(Icons.do_not_disturb_on_outlined),
                label: const Text('Auslassen'),
              ),
            ],
          ),
        ];
      case VaccinationAgendaItem(:final visit, :final doses):
        if (visit != null && item.appointmentReached) {
          return [VaccinationResultBar(child: child, visit: visit, doses: doses, onColor: on)];
        }
        return [
          if (visit == null)
            FilledButton.icon(
              onPressed: () => planVaccinationAppointment(context, ref, child, doses),
              icon: const Icon(Icons.edit_calendar_rounded),
              label: const Text('Termin eintragen'),
            )
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: on),
              onPressed: () => addVaccinationToCalendar(context, child, visit, doses),
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('In Kalender übernehmen'),
            ),
        ];
    }
  }
}

class _Line extends StatelessWidget {
  const new({required this.icon, required this.text, required this.color, this.onTap, this.tooltip});

  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: Gap.s),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color)),
          ),
          if (onTap != null) Icon(Icons.edit_calendar_rounded, size: 20, color: color),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: tooltip,
      child: InkWell(borderRadius: AppRadius.small, onTap: onTap, child: row),
    );
  }
}

/// Eine Zeile unter „Weitere Termine“.
class AgendaTile extends ConsumerWidget {
  const new({required this.child, required this.item, super.key});

  final Child child;
  final AgendaItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final item = this.item;
    final lines = [
      if (item case VaccinationAgendaItem(:final doses) when doses.length > 1) VaccinationTexts.doseList(doses),
      agendaWhen(item),
      if (item case VaccinationAgendaItem(:final sameDayExam?)) VaccinationTexts.togetherWith(sameDayExam),
    ];
    return ListTile(
      // Ausgelassenes grau – mit „Zurückholen“ statt Status.
      textColor: item.skipped ? scheme.onSurfaceVariant : null,
      leading: switch (item) {
        ExamAgendaItem(:final entry) => ExamBadge(entry.definition.title, entry.status, size: 40),
        VaccinationAgendaItem(:final doses) => CircleAvatar(
          radius: 20,
          backgroundColor: scheme.surfaceContainerHighest,
          child: Icon(
            item.appointment != null ? Icons.event_available_rounded : Icons.vaccines_outlined,
            color: item.needsAttention
                ? vaccinationStyle(doses.first.dose.status, scheme).color
                : scheme.onSurfaceVariant,
          ),
        ),
      },
      title: Text(agendaTitle(item)),
      subtitle: Text(lines.join('\n')),
      isThreeLine: lines.length > 1,
      trailing: switch (item) {
        ExamAgendaItem(:final entry) when item.skipped => TextButton(
          onPressed: () => resumeExam(context, ref, child, entry.definition),
          child: const Text('Zurückholen'),
        ),
        ExamAgendaItem(:final entry) when entry.status.needsAttention || item.appointment != null => StatusChip(
          entry.status,
          compact: true,
        ),
        VaccinationAgendaItem(:final doses) when item.needsAttention => VaccinationStatusChip(doses.first.dose.status),
        _ => const Icon(Icons.chevron_right_rounded),
      },
      onTap: () => openAgendaItem(context, ref, child, item),
    );
  }
}
