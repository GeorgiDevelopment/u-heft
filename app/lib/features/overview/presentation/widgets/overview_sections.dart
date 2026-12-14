import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/growth/presentation/widgets/percentile_chip.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';
import 'package:uheft/features/timeline/presentation/timeline_screen.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';

class AllDoneCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsets.all(20),
      child: Row(
        children: [
          Icon(Icons.celebration_rounded, size: 40),
          SizedBox(width: 16),
          Expanded(child: Text('Alle Untersuchungen aus dem Heft sind abgeschlossen.')),
        ],
      ),
    ),
  );
}

class LatestMeasurement extends ConsumerWidget {
  const new({required this.child, super.key});

  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(measurementsProvider(child.id)).value ?? const [];
    if (list.isEmpty) return const SizedBox.shrink();
    final last = list.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle('Letzte Messung · ${formatDate(last.date)}'),
        Card(
          child: InkWell(
            borderRadius: AppRadius.card,
            onTap: () => context.go(Routes.growth),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: MeasurementSummary(child: child, measurement: last),
            ),
          ),
        ),
      ],
    );
  }
}

class QuestionsCard extends ConsumerWidget {
  const new({required this.child, required this.nextExamId, super.key});

  final Child child;
  final String? nextExamId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider(child.id)).value ?? const [];
    final open = notes.where((n) => !n.done).length;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: const Icon(Icons.question_answer_outlined),
          title: const Text('Meine Fragen für die Praxis'),
          subtitle: Text(open == 0 ? 'Notiere, was dir auffällt' : '$open offen'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push(Routes.notes(examId: nextExamId)),
        ),
      ),
    );
  }
}

/// Fragen für die nächste Untersuchung – als Zeile in deren Karte.
class QuestionsLink extends ConsumerWidget {
  const new({required this.child, required this.examId, super.key});

  final Child child;
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider(child.id)).value ?? const [];
    final open = notes.where((n) => !n.done).length;
    final color = Theme.of(context).colorScheme.onPrimaryContainer;
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: color, padding: EdgeInsets.zero),
      onPressed: () => context.push(Routes.notes(examId: examId)),
      icon: const Icon(Icons.question_answer_outlined),
      label: Text(switch (open) {
        0 => 'Fragen für die Praxis notieren',
        1 => '1 Frage notiert',
        _ => '$open Fragen notiert',
      }),
    );
  }
}

/// Fortschritt je Bereich; jede Zeile führt in den passenden Filter der Vorsorge.
class OverviewProgress extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider);
    ({int done, int total}) exams(ExamKind kind) {
      final list = schedule.where((e) => e.definition.kind == kind);
      return (done: list.where((e) => e.status == ExamStatus.done).length, total: list.length);
    }

    final u = exams(ExamKind.pediatric);
    final z = exams(ExamKind.dental);
    // Impfungen: was laut Kalender bis heute empfohlen war – Künftiges zählt noch nicht mit.
    final doses = [
      for (final s in ref.watch(vaccinationStatusProvider))
        // Ausgelassene Impfungen zählen nur mit, soweit sie eingetragen sind.
        if (s.isRelevant) ...s.doses.where((d) => !s.skipped || d.status == DoseStatus.done),
    ];
    final vDone = doses.where((d) => d.status == DoseStatus.done).length;
    final vOpen = doses.where((d) => d.status.isActionable).length;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        child: Column(
          children: [
            _ProgressRow(
              icon: Icons.fact_check_outlined,
              label: 'U-Untersuchungen',
              done: u.done,
              total: u.total,
              filter: TimelineFilter.pediatric,
            ),
            _ProgressRow(
              icon: Icons.sentiment_satisfied_alt_rounded,
              label: 'Zahnarzt',
              done: z.done,
              total: z.total,
              filter: TimelineFilter.dental,
            ),
            if (ref.watch(vaccinationsEnabledProvider))
              _ProgressRow(
                icon: Icons.vaccines_outlined,
                // Nur was laut Impfkalender bis heute empfohlen war.
                label: 'Impfungen bis heute',
                done: vDone,
                total: vDone + vOpen,
                filter: TimelineFilter.vaccinations,
              ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const new({required this.icon, required this.label, required this.done, required this.total, required this.filter});

  final IconData icon;
  final String label;
  final int done;
  final int total;
  final TimelineFilter filter;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Icon(icon),
    title: Row(
      children: [
        Expanded(child: Text(label)),
        Text('$done von $total', style: Theme.of(context).textTheme.labelLarge),
      ],
    ),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: LinearProgressIndicator(value: total == 0 ? 0 : done / total, borderRadius: AppRadius.small),
    ),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.go(Routes.examsFiltered(filter.name)),
  );
}
