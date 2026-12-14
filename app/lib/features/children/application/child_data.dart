import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/children/data/children_repository.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';

/// Stand der Daten, aus denen die Hauptseiten des aktuellen Kindes entstehen: Terminplan, Agenda, Impfungen, Maße und
/// Fragen. Die abgeleiteten Provider (`scheduleProvider`, `agendaProvider`) rechnen ohne Daten mit leeren Listen –
/// Bildschirme zeigen sie erst, wenn dieser Stand da ist (`AsyncGate`).
final childDataProvider = Provider<AsyncValue<void>>((ref) {
  final child = ref.watch(currentChildProvider);
  final states = <AsyncValue<void>>[
    ref.watch(childrenProvider),
    ref.watch(selectedChildIdProvider),
    if (child != null) ...[
      ref.watch(examinationsProvider(child.id)),
      ref.watch(vaccinationsProvider(child.id)),
      ref.watch(vaccinationAppointmentsProvider(child.id)),
      ref.watch(measurementsProvider(child.id)),
      ref.watch(notesProvider(child.id)),
    ],
  ];
  for (final state in states) {
    if (state.hasError) return AsyncError<void>(state.error!, state.stackTrace ?? StackTrace.current);
  }
  return states.every((s) => s.hasValue) ? const AsyncData<void>(null) : const AsyncLoading<void>();
});
