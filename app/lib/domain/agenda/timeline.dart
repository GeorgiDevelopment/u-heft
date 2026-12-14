import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

/// Ein Eintrag der Zeitleiste: Untersuchung oder Impf-Gruppe.
sealed class TimelineNode {
  const new();

  /// Ab hier liegt der Eintrag nicht mehr in der Vergangenheit („Heute“-Linie).
  bool isCurrent(DateTime today);
}

class ExamNode extends TimelineNode {
  const new(this.entry);

  final ScheduleEntry entry;

  @override
  bool isCurrent(DateTime today) => !entry.window.last.isBefore(today);
}

class VaccinationNode extends TimelineNode {
  const new(this.group);

  final VaccinationGroup group;

  @override
  bool isCurrent(DateTime today) => group.kind != VaccinationGroupKind.done && !group.date.isBefore(today);
}

/// Untersuchungen in Katalog-Reihenfolge; Impf-Gruppen davor einsortiert, sobald eine Untersuchung später beginnt.
List<TimelineNode> buildTimeline(List<ScheduleEntry> schedule, List<VaccinationGroup> groups) {
  final nodes = <TimelineNode>[];
  var g = 0;
  for (final e in schedule) {
    while (g < groups.length && groups[g].date.isBefore(e.window.first)) {
      nodes.add(VaccinationNode(groups[g++]));
    }
    nodes.add(ExamNode(e));
  }
  for (; g < groups.length; g++) {
    nodes.add(VaccinationNode(groups[g]));
  }
  return nodes;
}
