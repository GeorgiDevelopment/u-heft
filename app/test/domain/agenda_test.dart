import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/agenda/agenda.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  // Mia: geboren 30.03.2026, heute 04.10.2026 – die U5 (6.–7. Monat) läuft.
  final birth = d(2026, 3, 30);
  final today = d(2026, 10, 4);
  const sixfold = Vaccines.sixInOne;

  List<AgendaItem> agenda({
    Map<String, ExamProgress> progress = const {},
    List<VaccinationRecord> records = const [],
    List<VaccinationVisit> visits = const [],
    bool history = false,
    bool vaccinationsEnabled = true,
  }) => buildAgenda(
    schedule: const ScheduleCalculator().build(birthDate: birth, today: today, progress: progress),
    today: today,
    vaccinations: const VaccinationScheduleCalculator().build(birthDate: birth, today: today, records: records),
    visits: visits,
    hasHistory: history,
    vaccinationsEnabled: vaccinationsEnabled,
  );

  Iterable<DoseKey> vaccinationKeys(List<AgendaItem> items) => [
    for (final i in items)
      if (i is VaccinationAgendaItem) ...i.doses.map((d) => d.key),
  ];

  test('ohne Termine: die fällige U5 zuerst, Impfungen ohne Historie nur ab der 1. Dosis', () {
    final items = agenda();
    final first = items.first as ExamAgendaItem;
    expect(first.entry.definition.id, 'U5');
    expect(first.needsAttention, isTrue);
    final keys = vaccinationKeys(items);
    expect(keys, contains(const DoseKey('mmr', 1)));
    expect(keys.every((k) => k.number == 1), isTrue);
    expect(keys, isNot(contains(const DoseKey('six_in_one', 1))), reason: 'nachholbar, aber keine Historie');
    expect(items.whereType<ExamAgendaItem>().map((e) => e.entry.status), isNot(contains(ExamStatus.done)));
  });

  test('ein Termin in den nächsten Tagen geht Nachholbarem vor', () {
    final items = agenda(
      progress: {'U5': ExamProgress(plannedDate: d(2026, 10, 9))},
      records: [VaccinationRecord(d(2026, 5, 30), sixfold)],
      history: true,
    );
    expect((items.first as ExamAgendaItem).entry.definition.id, 'U5');
    expect(items.first.appointment, d(2026, 10, 9));
    final catchUp = items.whereType<VaccinationAgendaItem>().first;
    expect(catchUp.needsAttention, isTrue);
    expect(catchUp.doses.map((d) => d.key), contains(const DoseKey('six_in_one', 2)));
  });

  test('ohne Termine: U5 mit Frist vor Nachholbarem ohne nahe Frist', () {
    final items = agenda(records: [VaccinationRecord(d(2026, 5, 30), sixfold)], history: true);
    expect((items.first as ExamAgendaItem).entry.definition.id, 'U5');
    final catchUp = items.whereType<VaccinationAgendaItem>().first;
    expect(catchUp.needsAttention, isTrue);
    expect(catchUp.deadline, isNull, reason: '6-fach ist bis zum 18. Geburtstag nachholbar – kein „bis 2044“');
    expect(catchUp.date, today, reason: 'jetzt möglich – nicht beim längst vergangenen Beginn');
  });

  test('Termin vorbei ohne Ergebnis: ganz oben, Ergebnis eintragbar', () {
    final items = agenda(progress: {'U5': ExamProgress(plannedDate: d(2026, 10, 1))});
    final first = items.first as ExamAgendaItem;
    expect(first.entry.definition.id, 'U5');
    expect(first.needsResult, isTrue);
    expect(first.appointmentReached, isTrue);
    expect(first.needsAttention, isFalse);
  });

  test('Termin mit Impfungen am Tag der U5: eigener Eintrag direkt danach, mit Hinweis', () {
    final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 9), doses: {const DoseKey('six_in_one', 2)});
    final items = agenda(
      progress: {'U5': ExamProgress(plannedDate: d(2026, 10, 9))},
      records: [VaccinationRecord(d(2026, 5, 30), sixfold)],
      visits: [visit],
      history: true,
    );
    expect((items[0] as ExamAgendaItem).entry.definition.id, 'U5');
    final second = items[1] as VaccinationAgendaItem;
    expect(second.visit, same(visit));
    expect(second.doses.map((d) => d.key), [const DoseKey('six_in_one', 2)]);
    expect(second.sameDayExam?.id, 'U5');
  });

  test('Termin mit Impfungen am Tag der Z1: kein Hinweis, der Zahnarzt impft nicht', () {
    final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 9), doses: {const DoseKey('six_in_one', 2)});
    final items = agenda(
      progress: {'Z1': ExamProgress(plannedDate: d(2026, 10, 9))},
      records: [VaccinationRecord(d(2026, 5, 30), sixfold)],
      visits: [visit],
      history: true,
    );
    final planned = items.whereType<VaccinationAgendaItem>().firstWhere((i) => i.visit != null);
    expect(planned.sameDayExam, isNull);
  });

  test('Kein Hinweis bei anderem Tag und bei erledigter Untersuchung', () {
    final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 9), doses: {const DoseKey('six_in_one', 2)});
    VaccinationAgendaItem planned(ExamProgress u5) => agenda(
      progress: {'U5': u5},
      records: [VaccinationRecord(d(2026, 5, 30), sixfold)],
      visits: [visit],
      history: true,
    ).whereType<VaccinationAgendaItem>().firstWhere((i) => i.visit != null);
    expect(planned(ExamProgress(plannedDate: d(2026, 10, 10))).sameDayExam, isNull);
    expect(planned(ExamProgress(plannedDate: d(2026, 10, 9), performedDate: d(2026, 10, 9))).sameDayExam, isNull);
  });

  group('Untersuchungen zum Mitnehmen der Impfung', () {
    List<String> near(String series, DateTime planned, {String exam = 'U5'}) {
      final status = const VaccinationScheduleCalculator().build(birthDate: birth, today: today, records: const []);
      final s = status.firstWhere((s) => s.series.id == series);
      final schedule = const ScheduleCalculator().build(
        birthDate: birth,
        today: today,
        progress: {exam: ExamProgress(plannedDate: planned)},
      );
      return [
        for (final e in examsNearDoses(schedule, [(series: s, dose: s.next!)], today)) e.definition.id,
      ];
    }

    test('schon offene Dosis: Abstand zählt ab heute, nicht ab Beginn des Zeitraums', () {
      expect(near('six_in_one', d(2026, 10, 14)), ['U5'], reason: 'Zeitraum begann vor über 60 Tagen');
      expect(near('six_in_one', d(2026, 12, 3)), ['U5'], reason: 'genau 60 Tage ab heute');
      expect(near('six_in_one', d(2026, 12, 4)), isEmpty, reason: '61 Tage ab heute');
    });

    test('Zahnarzt impft nicht: Z1 wird nicht angeboten', () {
      expect(near('six_in_one', d(2026, 10, 14), exam: 'Z1'), isEmpty);
    });

    test('künftige Dosis: Abstand zählt ab ihrem Beginn', () {
      expect(near('mmr', d(2026, 10, 14)), isEmpty, reason: 'U-Termin lange vor der Impfung');
    });
  });

  test('eigener Impftermin; erfüllt verschwindet er', () {
    final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 12), time: '10:00', doses: {const DoseKey('mmr', 1)});
    final planned = agenda(visits: [visit]).whereType<VaccinationAgendaItem>().firstWhere((i) => i.visit != null);
    expect(planned.appointment, d(2026, 10, 12));
    expect(planned.appointmentTime, '10:00');
    expect(planned.needsAttention, isFalse);

    const mmr = Vaccines.mmr;
    final done = agenda(visits: [visit], records: [VaccinationRecord(d(2026, 10, 12), mmr)]);
    expect(done.whereType<VaccinationAgendaItem>().where((i) => i.visit != null), isEmpty);
  });

  test('Impfungen ausgeschaltet → nur Untersuchungen', () {
    final visit = VaccinationVisit(id: 'a1', date: d(2026, 10, 12), doses: {const DoseKey('mmr', 1)});
    expect(agenda(visits: [visit], vaccinationsEnabled: false).whereType<VaccinationAgendaItem>(), isEmpty);
  });

  test('ausgelassen und noch möglich: grau am Ende, nie als Erstes', () {
    final items = agenda(progress: {'U5': const ExamProgress(declined: true)});
    final u5 = items.whereType<ExamAgendaItem>().singleWhere((i) => i.entry.definition.id == 'U5');
    expect(u5.skipped, isTrue);
    expect(u5.needsAttention, isFalse);
    expect(u5.appointmentReached, isFalse);
    expect(items.last, same(u5));
    expect(items.first, isNot(same(u5)));
  });

  test('ausgelassen und vorbei: nicht mehr in der Agenda', () {
    final items = agenda(progress: {'U3': const ExamProgress(declined: true)});
    expect(items.whereType<ExamAgendaItem>().map((i) => i.entry.definition.id), isNot(contains('U3')));
  });
}
