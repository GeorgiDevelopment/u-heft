import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/catalog/glossary.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

const _calc = VaccinationScheduleCalculator();

const _six = Vaccines.sixInOne;
const _mmr = Vaccines.mmr;
const _tdap = Vaccines.tdap;

SeriesStatus _series(
  String id, {
  required DateTime birth,
  required DateTime today,
  List<VaccinationRecord> records = const [],
  int? weeks,
}) => _calc
    .build(birthDate: birth, today: today, records: records, gestationalWeeks: weeks)
    .firstWhere((s) => s.series.id == id);

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

void main() {
  final birth = d(2026, 3, 30);

  group('gemeinsamer Zeitraum und Termin', () {
    final today = d(2026, 10, 4);

    test('überlappend: vom spätesten Beginn bis zum frühesten Ende', () {
      final at = d(2026, 6, 1);
      SeriesDose dose(String id) {
        final s = _series(id, birth: birth, today: at);
        return (series: s, dose: s.next!);
      }

      final a = dose('pneumo');
      final b = dose('six_in_one');
      final window = commonDoseWindow([a, b])!;
      expect(window.first, a.dose.from!.isAfter(b.dose.from!) ? a.dose.from : b.dose.from);
      expect(window.last, a.dose.until!.isBefore(b.dose.until!) ? a.dose.until : b.dose.until);
    });

    test('ohne Überlappung oder ohne Ende: kein Zeitraum', () {
      expect(commonDoseWindow([]), isNull);
      final rsv = _series('rsv', birth: d(2026, 3, 30), today: d(2026, 3, 31));
      final tdap = _series('tdap_1', birth: d(2026, 3, 30), today: d(2026, 3, 31));
      expect(
        commonDoseWindow([(series: rsv, dose: rsv.next!), (series: tdap, dose: tdap.next!)]),
        isNull,
        reason: 'RSV ist vorbei, bevor die Auffrischung beginnt',
      );
    });

    test('Termin ist ab seinem Tag fällig', () {
      final visit = VaccinationVisit(id: 'a', date: today, doses: const {});
      expect(visit.isDue(today), isTrue);
      expect(visit.isDue(today.add(const Duration(days: 1))), isTrue);
      expect(visit.isDue(today.subtract(const Duration(days: 1))), isFalse);
    });
  });

  test('Neugeborenes: 6-fach mit 2 Monaten empfohlen, später „bald“', () {
    expect(_series('six_in_one', birth: birth, today: d(2026, 5, 10)).status, DoseStatus.upcoming);
    final s = _series('six_in_one', birth: birth, today: d(2026, 6, 1));
    expect(s.status, DoseStatus.due);
    expect(s.next!.number, 1);
    expect(s.next!.until, d(2026, 6, 29));
  });

  test('Mindestabstand verschiebt die nächste Dosis', () {
    final s = _series(
      'six_in_one',
      birth: birth,
      today: d(2026, 8, 1),
      records: [VaccinationRecord(d(2026, 7, 1), _six)],
    );
    expect(s.doneCount, 1);
    expect(s.next!.from, d(2026, 8, 26), reason: '56 Tage nach der 1. Impfung');
    expect(s.status, DoseStatus.upcoming);
  });

  test('Frühgeborene bekommen das 3+1-Schema', () {
    expect(_series('six_in_one', birth: birth, today: d(2026, 6, 1), weeks: 34).doses, hasLength(4));
    expect(_series('six_in_one', birth: birth, today: d(2026, 6, 1), weeks: 39).doses, hasLength(3));
    expect(_series('pneumo', birth: birth, today: d(2026, 6, 1), weeks: 36).doses, hasLength(4));
  });

  test('Rotaviren: nach der 24. Lebenswoche nicht mehr vorgesehen und ausgeblendet', () {
    final s = _series('rota', birth: birth, today: d(2026, 10, 4));
    expect(s.status, DoseStatus.closed);
    expect(s.isRelevant, isFalse);
  });

  test('Pneumokokken: nachholbar bis zum 2. Geburtstag', () {
    expect(_series('pneumo', birth: birth, today: d(2027, 9, 1)).status, DoseStatus.catchUp);
    expect(_series('pneumo', birth: birth, today: d(2028, 3, 30)).status, DoseStatus.closed);
  });

  test('Ein Impfstoff zählt für jede Serie, die er abdeckt (MMR nur für MMR, MMRV auch für Windpocken)', () {
    final mmr = [VaccinationRecord(d(2027, 3, 1), _mmr)];
    expect(_series('mmr', birth: birth, today: d(2027, 3, 2), records: mmr).doneCount, 1);
    expect(_series('varicella', birth: birth, today: d(2027, 3, 2), records: mmr).doneCount, 0);
    final mmrv = [VaccinationRecord(d(2027, 3, 1), Vaccines.mmrv)];
    expect(_series('mmr', birth: birth, today: d(2027, 3, 2), records: mmrv).doneCount, 1);
    expect(_series('varicella', birth: birth, today: d(2027, 3, 2), records: mmrv).doneCount, 1);
  });

  test('Doppelte Einträge am selben Tag zählen einmal', () {
    final records = [VaccinationRecord(d(2026, 6, 1), _six), VaccinationRecord(d(2026, 6, 1), _six)];
    expect(_series('six_in_one', birth: birth, today: d(2026, 6, 2), records: records).doneCount, 1);
  });

  test('Auffrischungen zählen erst ab dem vorgesehenen Alter', () {
    final records = [
      for (final date in [d(2026, 6, 1), d(2026, 8, 1), d(2027, 3, 1)]) VaccinationRecord(date, _six),
    ];
    final s = _series('tdap_1', birth: birth, today: d(2031, 6, 1), records: records);
    expect(s.doneCount, 0, reason: '6-fach im Säuglingsalter ist keine Auffrischung');
    expect(s.status, DoseStatus.due);
    final after = _series(
      'tdap_1',
      birth: birth,
      today: d(2031, 8, 1),
      records: [...records, VaccinationRecord(d(2031, 7, 1), _tdap)],
    );
    expect(after.complete, isTrue);
  });

  test('HPV: zweite Impfung frühestens 5 Monate nach der ersten', () {
    final s = _series(
      'hpv',
      birth: birth,
      today: d(2036, 1, 1),
      records: [VaccinationRecord(d(2035, 6, 1), Vaccines.hpv)],
    );
    expect(s.next!.from, d(2035, 10, 29));
    expect(s.status, DoseStatus.due);
  });

  group('Nachholen und Folgedosen', () {
    final baby = d(2026, 3, 15);
    final today = d(2026, 11, 6);

    test('weit entfernte Nachholgrenze steht ohne Datum da (sonst „bis 2044“), nahe mit Datum', () {
      final six = _series('six_in_one', birth: baby, today: today);
      expect(six.status, DoseStatus.catchUp);
      expect(six.next!.until, isNull);
      expect(VaccinationTexts.status(six.next!), 'Kann nachgeholt werden');
      final pneumo = _series('pneumo', birth: baby, today: d(2027, 6, 1));
      expect(pneumo.next!.until, d(2028, 3, 14), reason: 'nachholbar bis zum 2. Geburtstag – weniger als ein Jahr');
    });

    test(
      'Folgedosis rechnet den Mindestabstand ab der frühestmöglichen vorherigen Dosis, nie in der Vergangenheit',
      () {
        final six = _series('six_in_one', birth: baby, today: today);
        expect(six.doses[1].from, d(2027, 1, 1), reason: '56 Tage nach heute – die 1. Impfung ist nachholbar');
        expect(six.doses[2].from, d(2027, 6, 30), reason: '180 Tage nach der 2.');
        final hpv = _series('hpv', birth: baby, today: today);
        expect(hpv.doses[0].from, d(2035, 3, 15));
        expect(hpv.doses[1].from, d(2035, 8, 12), reason: 'frühestens 5 Monate nach der 1. HPV-Impfung');
      },
    );

    test('Zeitleiste ohne eingetragene Impfungen: keine Folgedosen nachholbarer Serien', () {
      final all = _calc.build(birthDate: baby, today: today, records: const []);
      final keys = groupVaccinations(all, today: today, includeCatchUp: false).expand((g) => g.doses).map((x) => x.key);
      expect(keys, isNot(contains(const DoseKey('six_in_one', 3))));
      expect(keys, contains(const DoseKey('mmr', 1)));
    });

    test('Zeitleiste mit Historie: alles jetzt Nachholbare in einer Gruppe bei heute', () {
      final all = _calc.build(birthDate: baby, today: today, records: [VaccinationRecord(d(2026, 5, 15), _six)]);
      final now = groupVaccinations(all, today: today).where((g) => g.date == today).single;
      expect(now.status, DoseStatus.catchUp);
      expect(now.doses.map((x) => x.key), containsAll([const DoseKey('six_in_one', 2), const DoseKey('menb', 1)]));
    });
  });

  group('RSV-Prophylaxe nach Geburtsmonat', () {
    test('Geburt im Sommer: Herbst vor der ersten Saison', () {
      final s = _series('rsv', birth: d(2026, 6, 15), today: d(2026, 7, 1));
      expect(s.status, DoseStatus.later);
      expect(s.next!.from, d(2026, 9, 1));
      expect(_series('rsv', birth: d(2026, 6, 15), today: d(2026, 9, 10)).status, DoseStatus.due);
    });

    test('Geburt im Winter: möglichst bald nach der Geburt, nachholbar bis Ende März', () {
      expect(_series('rsv', birth: d(2026, 11, 2), today: d(2026, 11, 5)).status, DoseStatus.due);
      final s = _series('rsv', birth: d(2026, 11, 2), today: d(2027, 1, 10));
      expect(s.status, DoseStatus.catchUp);
      expect(s.next!.until, d(2027, 3, 31));
      expect(_series('rsv', birth: d(2026, 11, 2), today: d(2027, 4, 1)).status, DoseStatus.closed);
    });
  });

  test('Agenda: Nachholbares nur mit eingetragenen Impfungen, ohne Historie nur die 1. Dosis', () {
    final catchUp = _series('pneumo', birth: birth, today: d(2027, 9, 1));
    expect(isAgendaRelevant(catchUp, hasHistory: false), isFalse);
    expect(isAgendaRelevant(catchUp, hasHistory: true), isTrue);
    expect(isAgendaRelevant(_series('six_in_one', birth: birth, today: d(2026, 6, 1)), hasHistory: false), isTrue);
    expect(isAgendaRelevant(_series('mmr', birth: birth, today: d(2026, 6, 1)), hasHistory: false), isTrue);
    final second = _series(
      'six_in_one',
      birth: birth,
      today: d(2026, 8, 1),
      records: [VaccinationRecord(d(2026, 6, 1), _six)],
    );
    expect(isAgendaRelevant(second, hasHistory: true), isTrue);
  });

  test('DoseKey: Kodierung hin und zurück', () {
    expect(DoseKey.tryParse('six_in_one:2'), const DoseKey('six_in_one', 2));
    expect(const DoseKey('pneumo', 1).encode(), 'pneumo:1');
    expect(DoseKey.tryParse('kaputt'), isNull);
    expect(DoseKey.tryParse('x:0'), isNull);
  });

  group('Gruppen für die Zeitleiste', () {
    List<SeriesStatus> all({DateTime? today, List<VaccinationRecord> records = const []}) =>
        _calc.build(birthDate: birth, today: today ?? d(2026, 5, 1), records: records);

    test('offene Dosen gleichen Beginns zusammen, eingetragene nach Tag, jetzt Mögliches bei heute', () {
      final groups = groupVaccinations(
        all(today: d(2026, 6, 10), records: [VaccinationRecord(d(2026, 6, 1), _six)]),
        today: d(2026, 6, 10),
      );
      final done = groups.where((g) => g.kind == VaccinationGroupKind.done).single;
      expect(done.date, d(2026, 6, 1));
      expect(done.doses.single.series.series.id, 'six_in_one');
      final now = groups.firstWhere((g) => g.kind == VaccinationGroupKind.open && g.date == d(2026, 6, 10));
      expect(now.doses.map((x) => x.series.series.id), containsAll(['pneumo', 'menb']));
      expect(now.doses.map((x) => x.series.series.id), isNot(contains('six_in_one')));
      expect(now.status, DoseStatus.due);
      for (var i = 1; i < groups.length; i++) {
        expect(groups[i - 1].date.isAfter(groups[i].date), isFalse);
      }
    });

    test('ein Termin übernimmt seine Dosen, erfüllte Termine verschwinden', () {
      final visit = VaccinationVisit(
        id: 'a1',
        date: d(2026, 6, 2),
        doses: {const DoseKey('six_in_one', 1), const DoseKey('pneumo', 1)},
      );
      final groups = groupVaccinations(all(), today: d(2026, 5, 1), visits: [visit]);
      final planned = groups.singleWhere((g) => g.kind == VaccinationGroupKind.planned);
      expect(planned.doses.map((x) => x.key), {const DoseKey('six_in_one', 1), const DoseKey('pneumo', 1)});
      expect(
        groups.where((g) => g.kind == VaccinationGroupKind.open).expand((g) => g.doses).map((x) => x.key),
        isNot(contains(const DoseKey('six_in_one', 1))),
      );
      final afterwards = all(
        today: d(2026, 6, 3),
        records: [VaccinationRecord(d(2026, 6, 2), _six), VaccinationRecord(d(2026, 6, 2), Vaccines.pneumo)],
      );
      expect(
        groupVaccinations(
          afterwards,
          today: d(2026, 6, 3),
          visits: [visit],
        ).where((g) => g.kind == VaccinationGroupKind.planned),
        isEmpty,
      );
    });

    test('Altersangabe für Gruppentitel', () {
      expect(VaccinationTexts.ageAt(birth, birth), 'nach der Geburt');
      expect(VaccinationTexts.ageAt(birth, d(2026, 5, 11)), '6 Wochen');
      expect(VaccinationTexts.ageAt(birth, d(2026, 5, 30)), '2 Monate');
      expect(VaccinationTexts.ageAt(birth, d(2027, 6, 30)), '15 Monate');
      expect(VaccinationTexts.ageAt(birth, d(2031, 3, 30)), '5 Jahre');
    });
  });

  test('Katalog: IDs eindeutig, jede Serie nutzt bekannte Antigene und wird von ihrem Impfstoff abgedeckt', () {
    expect(Antigens.byId.length, Antigens.all.length);
    expect(Vaccines.byId.length, Vaccines.all.length);
    for (final s in vaccinationSchedule) {
      for (final a in s.antigens) {
        expect(Antigens.byId[a.id], same(a), reason: s.id);
      }
      expect(s.vaccine.covers(s), isTrue, reason: s.id);
      expect(Vaccines.byId[s.vaccine.id], same(s.vaccine), reason: s.id);
    }
    expect(vaccinationSchedule.map((s) => s.id).toSet().length, vaccinationSchedule.length);
  });

  test('Impfstoff-IDs sind stabil (stehen in der Datenbank)', () {
    expect(Vaccines.all.map((v) => v.id), [
      'rsv',
      'rota',
      'six_in_one',
      'pneumo',
      'menb',
      'mmr',
      'varicella',
      'mmrv',
      'tdap',
      'tdap_ipv',
      'hpv',
      'menacwy',
    ]);
  });

  test('alle Glossar-Verweise der Impfungen existieren', () {
    final keys = {
      for (final s in vaccinationSchedule) ?s.glossaryKey,
      for (final a in Antigens.all) ?a.glossaryKey,
      for (final v in Vaccines.all) ?v.glossaryKey,
      'stiko',
      'charge',
      'masernschutz_ifsg',
    };
    for (final k in keys) {
      expect(glossary.containsKey(k), isTrue, reason: k);
    }
  });

  test('Ausgelassene Serie: keine Hinweise, keine offenen Dosen, Termine zählen nicht', () {
    final all = _calc.build(birthDate: birth, today: d(2026, 6, 1), records: const [], skipped: {'six_in_one'});
    final six = all.firstWhere((s) => s.series.id == 'six_in_one');
    expect(six.skipped, isTrue);
    expect(isAgendaRelevant(six, hasHistory: true), isFalse);
    final groups = groupVaccinations(all, today: d(2026, 6, 1));
    expect(groups.expand((g) => g.doses).map((x) => x.series.series.id), isNot(contains('six_in_one')));
    final visit = VaccinationVisit(id: 'a', date: d(2026, 6, 2), doses: {const DoseKey('six_in_one', 1)});
    expect(visit.pending(all), isEmpty);
  });
}
