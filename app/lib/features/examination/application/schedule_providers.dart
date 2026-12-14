import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';

/// Terminplan des aktuellen Kindes.
final scheduleProvider = Provider<List<ScheduleEntry>>((ref) {
  final child = ref.watch(currentChildProvider);
  if (child == null) return const [];
  final exams = ref.watch(examinationsProvider(child.id)).value ?? const [];
  return const ScheduleCalculator().build(
    birthDate: child.birthDate,
    today: ref.watch(todayProvider),
    progress: examProgressOf(exams),
  );
});

/// Stand der Untersuchungen eines Kindes für den Terminplan.
Map<String, ExamProgress> examProgressOf(Iterable<Examination> exams) => {
  for (final e in exams)
    e.examId: ExamProgress(performedDate: e.performedDate, plannedDate: e.plannedDate, declined: e.declined),
};
