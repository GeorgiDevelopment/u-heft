import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/agenda/timeline.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  final today = d(2026, 10, 4);
  final schedule = const ScheduleCalculator().build(birthDate: d(2026, 3, 30), today: today);

  VaccinationGroup group(DateTime date, {VaccinationGroupKind kind = VaccinationGroupKind.open}) =>
      VaccinationGroup(kind: kind, date: date, doses: const []);

  String label(TimelineNode n) => switch (n) {
    ExamNode(:final entry) => entry.definition.id,
    VaccinationNode(:final group) => 'Impfung ${group.date.month}',
  };

  test('ohne Impfungen: Untersuchungen in Katalog-Reihenfolge', () {
    expect(buildTimeline(schedule, const []).map(label), schedule.map((e) => e.definition.id));
  });

  test('Impf-Gruppe steht vor der ersten Untersuchung, die später beginnt', () {
    final u5 = schedule.singleWhere((e) => e.definition.id == 'U5');
    final labels = buildTimeline(schedule, [
      group(u5.window.first.subtract(const Duration(days: 1))),
    ]).map(label).toList();
    final at = labels.indexWhere((l) => l.startsWith('Impfung'));
    final next = schedule.firstWhere((e) => !e.window.first.isBefore(u5.window.first));
    expect(labels[at + 1], next.definition.id);
  });

  test('Impf-Gruppe nach der letzten Untersuchung kommt ans Ende', () {
    expect(label(buildTimeline(schedule, [group(d(2050, 7, 1))]).last), 'Impfung 7');
  });

  test('Heute-Linie: Erledigtes und Vergangenes zählen nicht', () {
    expect(VaccinationNode(group(today)).isCurrent(today), isTrue);
    expect(VaccinationNode(group(today.subtract(const Duration(days: 1)))).isCurrent(today), isFalse);
    expect(VaccinationNode(group(today, kind: VaccinationGroupKind.done)).isCurrent(today), isFalse);
    final u5 = schedule.singleWhere((e) => e.definition.id == 'U5');
    expect(ExamNode(u5).isCurrent(u5.window.last), isTrue);
    expect(ExamNode(u5).isCurrent(u5.window.last.add(const Duration(days: 1))), isFalse);
  });
}
