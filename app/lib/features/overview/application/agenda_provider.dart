import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/domain/agenda/agenda.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';

/// Was beim aktuellen Kind ansteht – das Wichtigste zuerst (siehe [buildAgenda]).
final agendaProvider = Provider<List<AgendaItem>>((ref) {
  final child = ref.watch(currentChildProvider);
  if (child == null) return const [];
  final exams = ref.watch(examinationsProvider(child.id)).value ?? const [];
  return buildAgenda(
    schedule: ref.watch(scheduleProvider),
    today: ref.watch(todayProvider),
    vaccinations: ref.watch(vaccinationStatusProvider),
    visits: ref.watch(vaccinationVisitsListProvider),
    plannedTimes: {for (final e in exams) e.examId: e.plannedTime},
    hasHistory: ref.watch(vaccinationHistoryProvider),
    vaccinationsEnabled: ref.watch(vaccinationsEnabledProvider),
  );
});
