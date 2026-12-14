import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/age.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  group('Datumsrechnung', () {
    test('addMonths kappt auf Monatsende', () {
      expect(addMonths(d(2026, 1, 31), 1), d(2026, 2, 28));
      expect(addMonths(d(2028, 1, 31), 1), d(2028, 2, 29));
      expect(addMonths(d(2026, 3, 31), 1), d(2026, 4, 30));
      expect(addMonths(d(2026, 11, 15), 3), d(2027, 2, 15));
    });

    test('Age.at zählt Monate und Tage korrekt', () {
      expect(Age.at(d(2026, 1, 31), d(2026, 2, 28)), const Age(0, 1, 0));
      expect(Age.at(d(2026, 1, 15), d(2026, 8, 27)), const Age(0, 7, 12));
      expect(Age.at(d(2024, 2, 29), d(2026, 2, 28)), const Age(2, 0, 0));
      expect(Age.at(d(2026, 5, 1), d(2026, 4, 1)), const Age(0, 0, 0));
    });

    test('Age.format ist lesbar', () {
      expect(const Age(0, 0, 1).format(), '1 Tag');
      expect(const Age(0, 7, 12).format(), '7 Monate, 12 Tage');
      expect(const Age(2, 3, 5).format(), '2 Jahre, 3 Monate');
      expect(const Age(1, 0, 4).format(), '1 Jahr');
    });

    test('korrigiertes Alter bei Frühgeburt', () {
      expect(correctedBirthDate(d(2026, 1, 1), gestationalWeeks: 32), d(2026, 2, 26));
      expect(correctedBirthDate(d(2026, 1, 1), gestationalWeeks: 41), d(2026, 1, 1));
      expect(isPreterm(36), isTrue);
      expect(isPreterm(37), isFalse);
    });
  });

  group('Zeitfenster laut Heft', () {
    final birth = d(2026, 1, 1);

    test('U2 = 3.–10. Lebenstag', () {
      final r = examDefinition('U2').window.resolve(birth);
      expect(r.first, d(2026, 1, 3));
      expect(r.last, d(2026, 1, 10));
    });

    test('U3 = 4.–5. Lebenswoche', () {
      final r = examDefinition('U3').window.resolve(birth);
      expect(r.first, d(2026, 1, 22));
      expect(r.last, d(2026, 2, 4));
    });

    test('U4 = 3.–4. Lebensmonat', () {
      final r = examDefinition('U4').window.resolve(birth);
      expect(r.first, d(2026, 3, 1));
      expect(r.last, d(2026, 4, 30));
    });

    test('U9 = 60.–64. Lebensmonat', () {
      final r = examDefinition('U9').window.resolve(birth);
      expect(r.first, d(2030, 12, 1));
      expect(r.last, d(2031, 4, 30));
    });

    test('Z-Fenster schließen lückenlos aneinander an', () {
      final z = ['Z1', 'Z2', 'Z3', 'Z4', 'Z5', 'Z6'].map(examDefinition).toList();
      for (var i = 0; i < z.length - 1; i++) {
        final a = z[i].window.resolve(birth);
        final b = z[i + 1].window.resolve(birth);
        expect(addDays(a.last, 1), b.first, reason: '${z[i].id} → ${z[i + 1].id}');
      }
    });

    test('J1 = 13.–14. Geburtstag, möglich ab 12 bis vor dem 15. Geburtstag', () {
      final j1 = examDefinition('J1');
      expect(j1.window.resolve(birth).first, d(2039, 1, 1));
      expect(j1.window.resolve(birth).last, d(2039, 12, 31));
      expect(j1.effectiveTolerance.resolve(birth).first, d(2038, 1, 1));
      expect(j1.effectiveTolerance.resolve(birth).last, d(2040, 12, 31));
    });

    test('nur die J1 steht nicht im gelben Heft', () {
      expect(examCatalog.where((e) => !e.inBooklet).map((e) => e.id), ['J1']);
    });

    test('Toleranz umschließt immer das Zeitfenster', () {
      for (final e in examCatalog) {
        final w = e.window.resolve(birth);
        final t = e.effectiveTolerance.resolve(birth);
        expect(!t.first.isAfter(w.first) && !t.last.isBefore(w.last), isTrue, reason: e.id);
      }
    });
  });

  group('Status', () {
    const calc = ScheduleCalculator();
    final birth = d(2026, 1, 1);

    ExamStatus statusOf(String id, DateTime today, [ExamProgress p = const ExamProgress()]) =>
        calc.build(birthDate: birth, today: today, progress: {id: p}).firstWhere((e) => e.definition.id == id).status;

    test('fällig, überfällig, verpasst', () {
      expect(statusOf('U4', d(2026, 3, 15)), ExamStatus.due);
      expect(statusOf('U4', d(2026, 5, 10)), ExamStatus.overdue);
      expect(statusOf('U4', d(2026, 5, 20)), ExamStatus.missed);
    });

    test('demnächst und später', () {
      expect(statusOf('U4', d(2026, 2, 10)), ExamStatus.upcoming);
      expect(statusOf('U9', d(2026, 2, 10)), ExamStatus.later);
    });

    test('erledigt schlägt alles, geplant gilt nur für die Zukunft', () {
      expect(statusOf('U4', d(2026, 9, 1), ExamProgress(performedDate: d(2026, 3, 20))), ExamStatus.done);
      expect(statusOf('U4', d(2026, 3, 15), ExamProgress(plannedDate: d(2026, 3, 20))), ExamStatus.planned);
      expect(statusOf('U4', d(2026, 3, 25), ExamProgress(plannedDate: d(2026, 3, 20))), ExamStatus.due);
      expect(statusOf('S_HEARING', d(2026, 1, 2), const ExamProgress(declined: true)), ExamStatus.declined);
    });

    test('nextRelevant bevorzugt überfällige Untersuchungen', () {
      final entries = calc.build(
        birthDate: birth,
        today: d(2026, 3, 15),
        progress: {
          for (final id in ['U1', 'S_PULSOXY', 'S_NBS', 'S_CF', 'S_HEARING', 'U2', 'S_HIP'])
            id: ExamProgress(performedDate: birth),
        },
      );
      // U3 ist überfällig (Toleranz bis 8. Woche ist vorbei → verpasst), U4 fällig.
      expect(ScheduleCalculator.nextRelevant(entries)?.definition.id, 'U4');
    });

    test('nach allen Heft-Untersuchungen ist die J1 die nächste', () {
      final entries = calc.build(
        birthDate: d(2014, 2, 1),
        today: d(2026, 10, 4),
        progress: {
          for (final e in examCatalog.where((e) => e.inBooklet)) e.id: ExamProgress(performedDate: d(2020, 1, 1)),
        },
      );
      final next = ScheduleCalculator.nextRelevant(entries);
      expect(next?.definition.id, 'J1');
      expect(next?.status, ExamStatus.later);
    });

    test('bei gleichzeitig fälliger U5 und Z1 gewinnt die frühere Frist (U5)', () {
      final entries = calc.build(birthDate: d(2026, 3, 15), today: d(2026, 10, 2));
      expect(entries.firstWhere((e) => e.definition.id == 'Z1').status, ExamStatus.due);
      expect(ScheduleCalculator.nextRelevant(entries)?.definition.id, 'U5');
    });
  });
}
