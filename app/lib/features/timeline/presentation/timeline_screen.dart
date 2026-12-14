import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/agenda/timeline.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/children/presentation/child_switcher.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/timeline/presentation/widgets/timeline_tiles.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_group_sheet.dart';
import 'package:uheft/features/vaccination/presentation/vaccinations_screen.dart';

/// Filter der Vorsorge; `vaccinations` lässt sich per `?filter=vaccinations` öffnen.
enum TimelineFilter { all, pediatric, dental, vaccinations }

class TimelineScreen extends ConsumerStatefulWidget {
  const new({super.key, this.initialFilter});

  final TimelineFilter? initialFilter;

  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  late TimelineFilter _filter = widget.initialFilter ?? TimelineFilter.all;
  final _todayKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToToday());
  }

  @override
  void didUpdateWidget(TimelineScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final f = widget.initialFilter;
    if (f != null && f != oldWidget.initialFilter) _filter = f;
  }

  void _scrollToToday() {
    final ctx = _todayKey.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx, alignment: 0.05, duration: const Duration(milliseconds: 300));
  }

  void _select(TimelineFilter f) {
    setState(() => _filter = f);
    // Filter aus dem Link vergessen, damit derselbe Link später wieder greift.
    if (widget.initialFilter != null) context.go(Routes.exams);
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToToday());
  }

  bool _matches(ScheduleEntry e) => switch (_filter) {
    TimelineFilter.all => true,
    TimelineFilter.pediatric => e.definition.kind != ExamKind.dental,
    TimelineFilter.dental => e.definition.kind == ExamKind.dental,
    TimelineFilter.vaccinations => false,
  };

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    final vaccinationsOn = ref.watch(vaccinationsEnabledProvider);
    final filter = !vaccinationsOn && _filter == TimelineFilter.vaccinations ? TimelineFilter.all : _filter;
    final today = ref.watch(todayProvider);
    final schedule = ref.watch(scheduleProvider).where(_matches).toList();
    final exams = child == null ? const <Examination>[] : ref.watch(examinationsProvider(child.id)).value ?? const [];
    final byId = {for (final e in exams) e.examId: e};
    final groups = vaccinationsOn && filter == TimelineFilter.all
        ? ref.watch(vaccinationGroupsProvider)
        : const <VaccinationGroup>[];
    final nodes = buildTimeline(schedule, groups);
    final todayIndex = nodes.indexWhere((n) => n.isCurrent(today));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vorsorge'),
        actions: [
          if (filter == TimelineFilter.vaccinations) const AddVaccinationButton(),
          const ScanButton(),
          const SizedBox(width: Gap.s),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                for (final (f, label) in [
                  (TimelineFilter.all, 'Alle'),
                  (TimelineFilter.pediatric, 'U-Untersuchungen'),
                  (TimelineFilter.dental, 'Zahnarzt'),
                  if (vaccinationsOn) (TimelineFilter.vaccinations, VaccinationTexts.title),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: filter == f,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      // Vier Filter passen so auch auf schmale Telefone nebeneinander.
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      onSelected: (_) => _select(f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncGate(
              state: ref.watch(childDataProvider),
              child: filter == TimelineFilter.vaccinations
                  ? const VaccinationsView()
                  // Nur ~40 Einträge: alle bauen, damit zu „Heute“ gesprungen werden kann.
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      child: Column(
                        children: [
                          for (var i = 0; i < nodes.length; i++)
                            RailRow(
                              key: i == todayIndex ? _todayKey : null,
                              isFirst: i == 0,
                              isLast: i == nodes.length - 1,
                              showTodayMarker: i == todayIndex,
                              child: switch (nodes[i]) {
                                ExamNode(:final entry) => TimelineTile(entry: entry, exam: byId[entry.definition.id]),
                                VaccinationNode(:final group) => VaccinationTile(
                                  group: group,
                                  birth: child?.birthDate ?? today,
                                  onTap: child == null
                                      ? null
                                      : () => showVaccinationGroupSheet(context, ref, child, group, today: today),
                                ),
                              },
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
