import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/examination/presentation/attachment_view.dart';
import 'package:uheft/features/examination/presentation/widgets/exam_date_bar.dart';
import 'package:uheft/features/examination/presentation/widgets/exam_sections.dart';

class ExamDetailScreen extends ConsumerWidget {
  const new({required this.examId, super.key, this.initialTab});

  final String examId;

  /// 0 = Untersuchung (Standard), 1 = Heftseiten.
  final int? initialTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    final def = examById[examId];
    final data = ref.watch(childDataProvider);
    if (def != null && !data.hasValue) {
      return Scaffold(
        appBar: AppBar(title: Text(def.title)),
        body: AsyncGate(state: data, child: const SizedBox.shrink()),
      );
    }
    if (child == null || def == null) return const Scaffold(body: Center(child: Text('Nicht gefunden')));
    final entry = ref.watch(scheduleProvider).firstWhere((e) => e.definition.id == examId);
    final examState = ref.watch(examinationProvider((child.id, examId)));
    final exam = examState.value;
    // Heftseiten nur für Untersuchungen aus dem gelben Heft (nicht J1).
    final pages = def.inBooklet;

    return DefaultTabController(
      length: pages ? 2 : 1,
      initialIndex: pages ? initialTab ?? 0 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${def.title} · ${def.periodLabel}'),
          actions: [
            InfoButton(
              title: def.title,
              text: def.inBooklet
                  ? 'Die Angaben stammen aus deinem gelben Heft. Antippen bearbeitet einen Eintrag. '
                        'Fragen zum Ergebnis besprichst du am besten mit deiner Praxis.'
                  : 'Die Befunde der J1 bleiben in der Praxis. Hier steht nur, wann sie stattgefunden hat.',
            ),
          ],
          bottom: pages
              ? const TabBar(
                  tabs: [
                    Tab(text: 'Untersuchung'),
                    Tab(text: 'Heftseiten'),
                  ],
                )
              : null,
        ),
        // Das Terminfeld scrollt mit: Mit Ergebnis-Buttons und großer Schrift kann es hoch werden.
        body: AsyncGate(
          state: examState,
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(
                child: ExamDateBar(child: child, def: def, entry: entry, exam: exam),
              ),
            ],
            body: TabBarView(
              children: [
                ExamSections(child: child, def: def, entry: entry, exam: exam),
                if (pages && exam == null)
                  NoPagesYet(examId: examId)
                else if (pages)
                  AttachmentGrid(childId: child.id, examinationId: exam!.id, examId: examId),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
