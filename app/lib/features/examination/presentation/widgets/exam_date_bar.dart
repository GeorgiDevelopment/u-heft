import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/examination/presentation/appointment.dart';
import 'package:uheft/features/examination/presentation/skip_exam.dart';
import 'package:uheft/features/examination/presentation/widgets/quick_result_bar.dart';

/// Terminfeld oben im Untersuchungsdetail – in jedem Tab, Antippen ändert es direkt. Es führt durch den Ablauf:
/// „Termin eintragen“, geplant, Termin vorbei (nur noch bestätigen), durchgeführt; ausgelassen mit „Zurückholen“.
class ExamDateBar extends ConsumerWidget {
  const new({required this.child, required this.def, required this.entry, required this.exam, super.key});

  final Child child;
  final ExamDefinition def;
  final ScheduleEntry entry;
  final Examination? exam;

  Future<void> _changePerformed(BuildContext context, WidgetRef ref, DateTime current) async {
    final d = await pickDate(
      context,
      ref,
      initial: current,
      first: child.birthDate,
      past: true,
      help: '${def.title}: durchgeführt am',
    );
    if (d == null || d == current) return;
    await ref.read(examinationsRepositoryProvider).setPerformedDate(child.id, def.id, d);
    if (context.mounted) showSnack(context, 'Datum geändert');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = exam;
    final performed = e?.performedDate;
    final planned = entry.progress.plannedDate;
    final practice = e?.practiceName;
    final quick = performed == null && entry.canEnterResult;
    final ListTile tile;
    if (performed != null) {
      tile = ListTile(
        leading: const Icon(Icons.event_available_rounded),
        title: Text('Durchgeführt am ${formatDate(performed)}'),
        subtitle: practice == null ? null : Text(practice),
        trailing: const Icon(Icons.edit_calendar_rounded),
        onTap: () => _changePerformed(context, ref, performed),
      );
    } else if (entry.status == ExamStatus.declined) {
      tile = ListTile(
        leading: const Icon(Icons.do_not_disturb_on_outlined),
        title: const Text('Ausgelassen'),
        subtitle: entry.definition.isScreening ? const Text('Eltern wünschten keine Untersuchung') : null,
        trailing: TextButton(onPressed: () => resumeExam(context, ref, child, def), child: const Text('Zurückholen')),
      );
    } else if (planned != null) {
      final time = e?.plannedTime;
      final when = formatAppointment(planned, time);
      final inDays = relativeDays(planned.difference(entry.today).inDays);
      tile = ListTile(
        leading: const Icon(Icons.event_rounded),
        title: Text(quick ? 'Termin am $when' : 'Geplant: $when'),
        subtitle: quick ? (practice == null ? null : Text(practice)) : Text([?practice, inDays].join(' · ')),
        trailing: const Icon(Icons.edit_calendar_rounded),
        onTap: () => planAppointment(context, ref, child, entry),
      );
    } else {
      tile = ListTile(
        leading: const Icon(Icons.edit_calendar_rounded),
        title: const Text('Termin eintragen'),
        subtitle: Text(
          [
            'Empfohlen: ${formatRange(entry.window)}',
            // Toleranz laut Kinder-Richtlinie – so lange ist die Untersuchung noch möglich.
            if (entry.tolerance.last != entry.window.last) 'noch möglich bis ${formatDate(entry.tolerance.last)}',
          ].join('\n'),
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => planAppointment(context, ref, child, entry),
      );
    }
    final on = Theme.of(context).colorScheme.onPrimaryContainer;
    final calendar = !quick && performed == null && planned != null && e != null && entry.status != ExamStatus.declined;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.m, Gap.page, 0),
      child: AppCard(
        padding: EdgeInsets.zero,
        tone: quick ? CardTone.accent : CardTone.normal,
        child: ListTileTheme.merge(
          textColor: quick ? on : null,
          iconColor: quick ? on : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tile,
              if (quick)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
                  child: QuickResultBar(
                    child: child,
                    def: def,
                    date: entry.resultDate,
                    onColor: on,
                    confirmPlanned: planned != null,
                  ),
                ),
              if (calendar)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.m),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: () => addToCalendar(context, child, entry, e),
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: const Text('In Kalender übernehmen'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
