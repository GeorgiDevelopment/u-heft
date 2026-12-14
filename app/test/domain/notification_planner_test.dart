import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/reminders/notification_planner.dart';
import 'package:uheft/domain/reminders/notification_texts.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  const planner = NotificationPlanner();
  const calc = ScheduleCalculator();
  final birth = d(2026, 3, 30);
  final now = DateTime(2026, 10, 4, 12);

  ChildReminderInput mia({
    Map<String, ExamProgress> progress = const {},
    Map<String, String?> times = const {},
    List<VaccinationRecord> vaccinations = const [],
    List<VaccinationVisit> visits = const [],
    bool history = false,
    bool vaccinationsEnabled = true,
    String id = 'c1',
    String name = 'Mia',
    DateTime? birthDate,
  }) => ChildReminderInput(
    childId: id,
    firstName: name,
    schedule: calc.build(birthDate: birthDate ?? birth, today: d(2026, 10, 4), progress: progress),
    plannedTimes: times,
    vaccinations: const VaccinationScheduleCalculator().build(
      birthDate: birthDate ?? birth,
      today: d(2026, 10, 4),
      records: vaccinations,
    ),
    vaccinationVisits: visits,
    vaccinationHistory: history,
    vaccinationsEnabled: vaccinationsEnabled,
  );

  List<PlannedNotification> examsOf(List<PlannedNotification> all, String examId) => all
      .where(
        (n) => switch (n.target) {
          ExamTarget(examId: final id) => id == examId,
          _ => false,
        },
      )
      .toList();

  test('Zeitfenster: Beginn um 9 Uhr, Ende minus 7 Tage – nur in der Zukunft', () {
    final plan = planner.plan([mia()], now: now);
    // U6: 10.–12. Lebensmonat → 30.12.2026 bis 29.03.2027 (Mia, geboren 30.03.2026).
    final u6 = examsOf(plan, 'U6');
    expect(u6.map((n) => n.kind), [NotificationKind.examWindowOpens, NotificationKind.examWindowEndsSoon]);
    expect(u6.first.fireAt, DateTime(2026, 12, 30, 9));
    expect(u6.last.fireAt, DateTime(2027, 3, 22, 9));
    // U5 läuft gerade (6.–7. Monat): Beginn liegt in der Vergangenheit, Ende noch nicht.
    expect(examsOf(plan, 'U5').map((n) => n.kind), [NotificationKind.examWindowEndsSoon]);
    expect(plan.every((n) => n.fireAt.isAfter(now)), isTrue);
  });

  test('erledigt, abgelehnt und Screenings bekommen keine Erinnerung', () {
    final plan = planner.plan([
      mia(progress: {'U6': ExamProgress(performedDate: d(2027, 2, 1))}),
    ], now: now);
    expect(examsOf(plan, 'U6'), isEmpty);
    expect(plan.where((n) => n.subject.startsWith('S_')), isEmpty);
    expect(plan.where((n) => n.target is ExamTarget && (n.target as ExamTarget).examId.startsWith('S_')), isEmpty);
  });

  test('mit Termin nur der Vorabend um 18 Uhr – mit Uhrzeit', () {
    final plan = planner.plan([
      mia(
        progress: {'U5': ExamProgress(plannedDate: d(2026, 10, 20))},
        times: {'U5': '10:30'},
      ),
    ], now: now);
    final u5 = examsOf(plan, 'U5');
    expect(u5.single.kind, NotificationKind.examAppointmentEve);
    expect(u5.single.fireAt, DateTime(2026, 10, 19, 18));
    expect(NotificationTexts.of(u5.single, generic: false).body, 'Morgen um 10:30 Uhr ist der Termin.');
  });

  test('kurze Zeitfenster (U2, U3) ohne „endet in einer Woche“', () {
    final newborn = mia(birthDate: d(2026, 10, 3));
    final plan = planner.plan([newborn], now: now);
    expect(examsOf(plan, 'U2').map((n) => n.kind), [NotificationKind.examWindowOpens]);
    expect(examsOf(plan, 'U3').map((n) => n.kind), [NotificationKind.examWindowOpens]);
  });

  test('J1 ist dabei', () {
    final teen = mia(birthDate: d(2014, 2, 1));
    final j1 = examsOf(planner.plan([teen], now: now), 'J1');
    expect(j1.first.fireAt, DateTime(2027, 2, 1, 9));
  });

  group('Impfungen', () {
    test('ohne eingetragene Impfungen nur erste Dosen', () {
      final plan = planner.plan([mia()], now: now);
      final vacc = plan.where((n) => n.kind == NotificationKind.vaccinationRecommended).toList();
      expect(vacc, isNotEmpty);
      expect(vacc.every((n) => n.target is VaccinationsTarget), isTrue);
      expect(vacc.every((n) => !n.subject.contains('2. Impfung') && !n.subject.contains('3. Impfung')), isTrue);
    });

    test('mit eingetragener Historie auch Folgedosen', () {
      const sixfold = Vaccines.sixInOne;
      final plan = planner.plan([
        mia(
          history: true,
          vaccinations: [VaccinationRecord(d(2026, 5, 30), sixfold), VaccinationRecord(d(2026, 7, 30), sixfold)],
        ),
      ], now: now);
      expect(plan.any((n) => n.subject.contains('3. Impfung')), isTrue);
    });

    test('Impftermin: Vorabend um 18 Uhr, keine „ab heute empfohlen“-Erinnerung für seine Dosen', () {
      final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 20), time: '10:00', doses: {const DoseKey('mmr', 1)});
      final plan = planner.plan([
        mia(visits: [visit]),
      ], now: now);
      final eve = plan.singleWhere((n) => n.kind == NotificationKind.vaccinationAppointmentEve);
      expect(eve.fireAt, DateTime(2026, 10, 19, 18));
      expect(eve.subject, 'Impfung');
      expect(eve.appointmentTime, '10:00');
      expect(eve.target, isA<VaccinationsTarget>());
      expect(NotificationTexts.of(eve, generic: false).body, 'Morgen um 10:00 Uhr ist der Termin.');
      expect(
        plan.where((n) => n.kind == NotificationKind.vaccinationRecommended && n.subject.startsWith('Masern')),
        isEmpty,
      );
    });

    test('Impftermin am Tag der U5: eine Erinnerung für beides', () {
      final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 20), doses: {const DoseKey('mmr', 1)});
      final plan = planner.plan([
        mia(
          progress: {'U5': ExamProgress(plannedDate: d(2026, 10, 20))},
          visits: [visit],
        ),
      ], now: now);
      expect(plan.where((n) => n.kind == NotificationKind.vaccinationAppointmentEve), isEmpty);
      expect(examsOf(plan, 'U5').single.subject, 'U5 + Impfungen');
    });

    test('Impftermin am Tag der Z1: zwei Erinnerungen, der Zahnarzt impft nicht', () {
      final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 20), doses: {const DoseKey('mmr', 1)});
      final plan = planner.plan([
        mia(
          progress: {'Z1': ExamProgress(plannedDate: d(2026, 10, 20))},
          visits: [visit],
        ),
      ], now: now);
      expect(plan.where((n) => n.kind == NotificationKind.vaccinationAppointmentEve), hasLength(1));
      expect(examsOf(plan, 'Z1').single.subject, 'Z1');
    });

    test('abgeschaltet → keine Impf-Erinnerungen', () {
      final plan = planner.plan([mia(vaccinationsEnabled: false)], now: now);
      expect(plan.where((n) => n.kind == NotificationKind.vaccinationRecommended), isEmpty);
    });
  });

  test('höchstens 60, die frühesten zuerst', () {
    final children = [for (var i = 0; i < 6; i++) mia(id: 'c$i', name: 'Kind $i', birthDate: d(2026, 9, 20 + i))];
    final plan = planner.plan(children, now: now);
    expect(plan, hasLength(60));
    for (var i = 1; i < plan.length; i++) {
      expect(!plan[i].fireAt.isBefore(plan[i - 1].fireAt), isTrue);
    }
    expect(plan.map((n) => n.id).toSet(), hasLength(60), reason: 'IDs eindeutig');
  });

  test('IDs bleiben über Neuplanungen gleich', () {
    final a = planner.plan([mia()], now: now);
    final b = planner.plan([mia()], now: now.add(const Duration(hours: 1)));
    final ids = {for (final n in a) '${n.kind}|${n.subject}': n.id};
    for (final n in b) {
      if (ids.containsKey('${n.kind}|${n.subject}')) expect(n.id, ids['${n.kind}|${n.subject}']);
    }
    expect(
      NotificationPlanner.stableId(NotificationKind.examWindowOpens, 'c1', 'U5'),
      NotificationPlanner.stableId(NotificationKind.examWindowOpens, 'c1', 'U5'),
    );
  });

  test('Texte: neutral, bei App-Sperre ohne Namen', () {
    final plan = planner.plan([
      mia(progress: {'U5': ExamProgress(plannedDate: d(2026, 10, 20))}),
      mia(id: 'c2', name: 'Ben', birthDate: d(2025, 1, 2)),
    ], now: now);
    for (final n in plan) {
      final detailed = NotificationTexts.of(n, generic: false);
      final generic = NotificationTexts.of(n, generic: true);
      for (final text in [detailed.title, detailed.body]) {
        expect(text.toLowerCase(), isNot(anyOf(contains('überfällig'), contains('verpasst'), contains('sofort'))));
      }
      expect('${generic.title} ${generic.body}', isNot(anyOf(contains('Mia'), contains('Ben'), contains(n.subject))));
    }
    final opens = plan.firstWhere((n) => n.kind == NotificationKind.examWindowOpens);
    expect(NotificationTexts.of(opens, generic: false).title, '${opens.subject} für ${opens.childName}');
  });

  test('ausgelassene Impfung: keine Erinnerung', () {
    final input = ChildReminderInput(
      childId: 'c1',
      firstName: 'Mia',
      schedule: calc.build(birthDate: birth, today: d(2026, 10, 4)),
      vaccinations: const VaccinationScheduleCalculator().build(
        birthDate: birth,
        today: d(2026, 10, 4),
        records: const [],
        skipped: {'mmr'},
      ),
    );
    final plan = planner.plan([input], now: now);
    expect(plan.where((n) => n.subject.startsWith('Masern')), isEmpty);
  });
}
