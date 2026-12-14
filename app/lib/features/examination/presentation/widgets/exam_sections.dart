import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/examination/presentation/widgets/prep_section.dart';
import 'package:uheft/features/examination/presentation/widgets/result_section.dart';

/// Vorbereitung und Ergebnis auf einer Seite: Was gerade dran ist, steht offen oben, das andere zugeklappt darunter.
class ExamSections extends ConsumerWidget {
  const new({required this.child, required this.def, required this.entry, required this.exam, super.key});

  final Child child;
  final ExamDefinition def;
  final ScheduleEntry entry;
  final Examination? exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = exam;
    final findingsState = e == null ? null : ref.watch(findingsProvider(e.id));
    final findings = findingsState?.value ?? const <String, Object?>{};
    final hasResult = entry.status == ExamStatus.done || e?.performedDate != null || findings.isNotEmpty;
    // Sobald der Termin erreicht ist, geht es ums Eintragen – die Vorbereitung ist vorbei.
    final resultFirst = hasResult || (entry.canEnterResult && entry.progress.plannedDate != null);
    final prep = _Section(
      id: 'prep-$resultFirst',
      title: 'Vorbereitung',
      expanded: !resultFirst,
      child: PrepSection(child: child, def: def),
    );
    final result = _Section(
      id: 'result-$resultFirst',
      title: 'Ergebnis',
      subtitle: hasResult ? null : 'Noch nichts eingetragen',
      expanded: resultFirst,
      child: ResultSection(child: child, def: def, entry: entry, exam: e),
    );
    return AsyncGate(
      state: findingsState ?? const AsyncData<void>(null),
      child: ListView(
        padding: listPadding(context, top: Gap.m),
        children: [
          if (resultFirst) result else prep,
          const SizedBox(height: Gap.m),
          if (resultFirst) prep else result,
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.id, required this.title, required this.expanded, required this.child, this.subtitle});

  /// Ändert sich mit der Reihenfolge, damit der Abschnitt danach wieder im passenden Zustand beginnt.
  final String id;
  final String title;
  final String? subtitle;
  final bool expanded;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: ExpansionTile(
      key: PageStorageKey<String>(id),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: subtitle == null ? null : Text(subtitle!),
      initiallyExpanded: expanded,
      shape: const Border(),
      collapsedShape: const Border(),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      childrenPadding: const EdgeInsets.fromLTRB(Gap.l, 0, Gap.l, Gap.l),
      children: [child],
    ),
  );
}
