import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';

void main() {
  final birth = DateTime.utc(2026, 3, 30);
  final today = DateTime.utc(2026, 10, 4);

  ScheduleEntry u6({DateTime? planned}) => const ScheduleCalculator()
      .build(
        birthDate: birth,
        today: today,
        progress: {'U6': ExamProgress(plannedDate: planned)},
      )
      .singleWhere((e) => e.definition.id == 'U6');

  test('Termin vor dem Zeitraum erreicht: Ergebnis eintragbar, am Termindatum', () {
    final early = u6(planned: DateTime.utc(2026, 10));
    expect(early.today.isBefore(early.tolerance.first), isTrue, reason: 'Termin lag vor dem möglichen Zeitraum');
    expect(early.canEnterResult, isTrue);
    expect(early.resultDate, DateTime.utc(2026, 10));
  });

  test('Termin noch nicht erreicht oder kein Termin vor dem Zeitraum: kein Ergebnis', () {
    expect(u6(planned: DateTime.utc(2026, 12)).canEnterResult, isFalse);
    expect(u6().canEnterResult, isFalse);
  });
}
