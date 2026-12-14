// Impfkalender der STIKO für Säuglinge, Kinder und Jugendliche.
//
// Quelle: Empfehlungen der Ständigen Impfkommission beim RKI 2026,
// Epidemiologisches Bulletin 4/2026 (22.01.2026), Tabelle 1 und 11A–C;
// RSV-Prophylaxe ergänzt um Epid Bull 37/2026. Jährlich im Januar prüfen.
// Nur Standardimpfungen – keine Indikations-,
// Reise- oder Erwachsenenimpfungen.
//
// Impfstoff-IDs ([Vaccines]) stehen in der Datenbank – niemals umbenennen, nur ergänzen.
import 'package:uheft/domain/time/age_window.dart';

const vaccinationSource = 'STIKO-Impfkalender 2026 (Epidemiologisches Bulletin 4/2026)';
const vaccinationSourceShort = 'Stand: STIKO 2026';
const vaccinationSourceUrl = 'https://www.rki.de/impfkalender';

/// Ein Erreger bzw. Schutz, gegen den geimpft wird. Nur intern: Damit wird ermittelt, für welche Serien ein
/// Impfstoff zählt (z. B. MMRV für MMR und Windpocken).
class Antigen {
  const new(this.id, this.label, {this.glossaryKey});

  final String id;
  final String label;
  final String? glossaryKey;
}

abstract final class Antigens {
  static const tetanus = Antigen('tetanus', 'Tetanus');
  static const diphtheria = Antigen('diphtheria', 'Diphtherie');
  static const pertussis = Antigen('pertussis', 'Keuchhusten');
  static const hib = Antigen('hib', 'Hib');
  static const polio = Antigen('polio', 'Kinderlähmung (Polio)');
  static const hepb = Antigen('hepb', 'Hepatitis B');
  static const pneumo = Antigen('pneumo', 'Pneumokokken', glossaryKey: 'pneumokokken');
  static const rota = Antigen('rota', 'Rotaviren', glossaryKey: 'rotaviren');
  static const menb = Antigen('menb', 'Meningokokken B', glossaryKey: 'meningokokken_b');
  static const menacwy = Antigen('menacwy', 'Meningokokken ACWY', glossaryKey: 'meningokokken_acwy');
  static const measles = Antigen('measles', 'Masern', glossaryKey: 'mmr');
  static const mumps = Antigen('mumps', 'Mumps', glossaryKey: 'mmr');
  static const rubella = Antigen('rubella', 'Röteln', glossaryKey: 'mmr');
  static const varicella = Antigen('varicella', 'Windpocken', glossaryKey: 'varizellen');
  static const hpv = Antigen('hpv', 'HPV', glossaryKey: 'hpv');
  static const rsv = Antigen('rsv_mab', 'RSV-Antikörper', glossaryKey: 'rsv_prophylaxe');

  static const all = [
    tetanus,
    diphtheria,
    pertussis,
    hib,
    polio,
    hepb,
    pneumo,
    rota,
    menb,
    menacwy,
    measles,
    mumps,
    rubella,
    varicella,
    hpv,
    rsv,
  ];

  static final byId = {for (final a in all) a.id: a};
}

/// Ein Standard-Impfstoff, wie er laut Impfkalender gegeben wird. Freie Kombinationen gibt es nicht.
class Vaccine {
  const new(this.id, this.name, this.antigens, {this.glossaryKey});

  /// Steht in der Datenbank – nie umbenennen.
  final String id;

  /// Kurzname, überall gleich (Liste, Zeitachse, PDF, Erinnerungen).
  final String name;
  final List<Antigen> antigens;
  final String? glossaryKey;

  Set<String> get antigenIds => {for (final a in antigens) a.id};

  /// Zählt dieser Impfstoff für [series]?
  bool covers(VaccineSeries series) => antigenIds.containsAll(series.antigens.map((a) => a.id));
}

const _sixInOne = [
  Antigens.tetanus,
  Antigens.diphtheria,
  Antigens.pertussis,
  Antigens.hib,
  Antigens.polio,
  Antigens.hepb,
];

abstract final class Vaccines {
  static const rsv = Vaccine('rsv', 'RSV-Prophylaxe', [Antigens.rsv], glossaryKey: 'rsv_prophylaxe');
  static const rota = Vaccine('rota', 'Rotaviren', [Antigens.rota], glossaryKey: 'rotaviren');
  static const sixInOne = Vaccine('six_in_one', '6-fach', _sixInOne, glossaryKey: 'sechsfach_impfung');
  static const pneumo = Vaccine('pneumo', 'Pneumokokken', [Antigens.pneumo], glossaryKey: 'pneumokokken');
  static const menb = Vaccine('menb', 'Meningokokken B', [Antigens.menb], glossaryKey: 'meningokokken_b');
  static const mmr = Vaccine('mmr', 'MMR', [Antigens.measles, Antigens.mumps, Antigens.rubella], glossaryKey: 'mmr');
  static const mmrv = Vaccine('mmrv', 'MMRV', [
    Antigens.measles,
    Antigens.mumps,
    Antigens.rubella,
    Antigens.varicella,
  ], glossaryKey: 'mmr');
  static const varicella = Vaccine('varicella', 'Windpocken', [Antigens.varicella], glossaryKey: 'varizellen');
  static const tdap = Vaccine('tdap', 'Tdap-Auffrischung', [
    Antigens.tetanus,
    Antigens.diphtheria,
    Antigens.pertussis,
  ], glossaryKey: 'auffrischimpfung');
  static const tdapIpv = Vaccine('tdap_ipv', 'Tdap-IPV-Auffrischung', [
    Antigens.tetanus,
    Antigens.diphtheria,
    Antigens.pertussis,
    Antigens.polio,
  ], glossaryKey: 'auffrischimpfung');
  static const hpv = Vaccine('hpv', 'HPV', [Antigens.hpv], glossaryKey: 'hpv');
  static const menacwy = Vaccine('menacwy', 'Meningokokken ACWY', [
    Antigens.menacwy,
  ], glossaryKey: 'meningokokken_acwy');

  /// Reihenfolge im Formular (etwa nach Alter der ersten Gabe).
  static const all = [rsv, rota, sixInOne, pneumo, menb, mmr, varicella, mmrv, tdap, tdapIpv, hpv, menacwy];

  static final byId = {for (final v in all) v.id: v};
}

/// Eine Dosis einer Impfserie.
class DoseSpec {
  const new(this.label, this.recommended, {this.minIntervalDays = 0});

  /// z. B. „1. Impfung“, „Auffrischung“.
  final String label;

  /// Empfohlenes Alter (Fenster ab Geburt).
  final AgeWindow recommended;

  /// Mindestabstand zur vorherigen Dosis.
  final int minIntervalDays;
}

enum SeriesKind {
  vaccination,

  /// Passive Immunisierung (Antikörper) – keine Impfung im engeren Sinn.
  prophylaxis,
}

/// Eine Impfserie, z. B. „6-fach“ oder „MMR“.
class VaccineSeries {
  const new({
    required this.id,
    required this.title,
    required this.antigens,
    required this.doses,
    required this.catchUpUntil,
    required this.vaccine,
    this.prematureDoses,
    this.countsFrom = const AgeOffset(),
    this.kind = SeriesKind.vaccination,
    this.note,
    this.glossaryKey,
  });

  /// Stabil, z. B. für Erinnerungen.
  final String id;
  final String title;

  /// Der Standard-Impfstoff dieser Serie (Vorauswahl beim Eintragen).
  final Vaccine vaccine;

  /// Eine Impfung zählt für die Serie, wenn sie alle diese Antigene enthält.
  final List<Antigen> antigens;
  final List<DoseSpec> doses;

  /// Abweichendes Schema für Frühgeborene (vor der 37. SSW), z. B. 3+1.
  final List<DoseSpec>? prematureDoses;

  /// Bis zu diesem Alter (exklusiv) kann nachgeholt werden.
  final AgeOffset catchUpUntil;

  /// Impfungen vor diesem Alter zählen nicht (z. B. Auffrischungen).
  final AgeOffset countsFrom;
  final SeriesKind kind;

  /// Kurzer Zusatz, z. B. zu Impfstoff-abhängigen Schemata.
  final String? note;
  final String? glossaryKey;

  List<DoseSpec> dosesFor({required bool premature}) => premature ? (prematureDoses ?? doses) : doses;
}

AgeWindow _months(int from, int to) => AgeWindow(AgeOffset.months(from), AgeOffset.months(to));
AgeWindow _years(int from, int to) => AgeWindow(AgeOffset.years(from), AgeOffset.years(to));

/// Die RSV-Prophylaxe hängt vom Geburtsmonat ab und wird gesondert berechnet
/// (siehe `VaccinationScheduleCalculator`). Die Dosis hier dient nur der Anzeige.
final rsvSeries = VaccineSeries(
  id: 'rsv',
  title: 'RSV-Prophylaxe',
  vaccine: Vaccines.rsv,
  antigens: const [Antigens.rsv],
  doses: [DoseSpec('Einmalige Gabe', _months(0, 1))],
  catchUpUntil: const AgeOffset.years(1),
  kind: SeriesKind.prophylaxis,
  note: 'Antikörper gegen RSV vor bzw. in der ersten RSV-Saison (Oktober bis März).',
  glossaryKey: 'rsv_prophylaxe',
);

final vaccinationSchedule = <VaccineSeries>[
  rsvSeries,
  VaccineSeries(
    id: 'rota',
    title: 'Rotaviren',
    vaccine: Vaccines.rota,
    antigens: const [Antigens.rota],
    doses: [
      const DoseSpec('1. Schluckimpfung', AgeWindow(AgeOffset.weeks(6), AgeOffset.weeks(9))),
      DoseSpec('2. Schluckimpfung', _months(2, 3), minIntervalDays: 28),
    ],
    catchUpUntil: const AgeOffset.weeks(24),
    note:
        'Je nach Impfstoff 2 oder 3 Schluckimpfungen; die Serie sollte bis zur 24. bzw. 32. Lebenswoche '
        'abgeschlossen sein.',
    glossaryKey: 'rotaviren',
  ),
  VaccineSeries(
    id: 'six_in_one',
    title: '6-fach',
    vaccine: Vaccines.sixInOne,
    antigens: _sixInOne,
    doses: [
      DoseSpec('1. Impfung', _months(2, 3)),
      DoseSpec('2. Impfung', _months(4, 5), minIntervalDays: 56),
      DoseSpec('3. Impfung', _months(11, 15), minIntervalDays: 180),
    ],
    prematureDoses: [
      DoseSpec('1. Impfung', _months(2, 3)),
      DoseSpec('2. Impfung', _months(3, 4), minIntervalDays: 28),
      DoseSpec('3. Impfung', _months(4, 5), minIntervalDays: 28),
      DoseSpec('4. Impfung', _months(11, 15), minIntervalDays: 180),
    ],
    catchUpUntil: const AgeOffset.years(18),
    note:
        'Tetanus, Diphtherie, Keuchhusten, Hib, Kinderlähmung, Hepatitis B. Hib wird nur bis zum 5. Geburtstag '
        'nachgeholt.',
    glossaryKey: 'sechsfach_impfung',
  ),
  VaccineSeries(
    id: 'pneumo',
    title: 'Pneumokokken',
    vaccine: Vaccines.pneumo,
    antigens: const [Antigens.pneumo],
    doses: [
      DoseSpec('1. Impfung', _months(2, 3)),
      DoseSpec('2. Impfung', _months(4, 5), minIntervalDays: 56),
      DoseSpec('3. Impfung', _months(11, 15), minIntervalDays: 180),
    ],
    prematureDoses: [
      DoseSpec('1. Impfung', _months(2, 3)),
      DoseSpec('2. Impfung', _months(3, 4), minIntervalDays: 28),
      DoseSpec('3. Impfung', _months(4, 5), minIntervalDays: 28),
      DoseSpec('4. Impfung', _months(11, 15), minIntervalDays: 180),
    ],
    catchUpUntil: const AgeOffset.years(2),
    glossaryKey: 'pneumokokken',
  ),
  VaccineSeries(
    id: 'menb',
    title: 'Meningokokken B',
    vaccine: Vaccines.menb,
    antigens: const [Antigens.menb],
    doses: [
      DoseSpec('1. Impfung', _months(2, 3)),
      DoseSpec('2. Impfung', _months(4, 5), minIntervalDays: 56),
      DoseSpec('3. Impfung', _months(12, 15), minIntervalDays: 180),
    ],
    catchUpUntil: const AgeOffset.years(5),
    note: 'Bei späterem Beginn ändert sich die Zahl der Impfungen – die Praxis legt das Schema fest.',
    glossaryKey: 'meningokokken_b',
  ),
  VaccineSeries(
    id: 'mmr',
    title: 'MMR',
    vaccine: Vaccines.mmr,
    antigens: const [Antigens.measles, Antigens.mumps, Antigens.rubella],
    doses: [DoseSpec('1. Impfung', _months(11, 15)), DoseSpec('2. Impfung', _months(15, 24), minIntervalDays: 28)],
    catchUpUntil: const AgeOffset.years(18),
    glossaryKey: 'mmr',
  ),
  VaccineSeries(
    id: 'varicella',
    title: 'Windpocken',
    vaccine: Vaccines.varicella,
    antigens: const [Antigens.varicella],
    doses: [DoseSpec('1. Impfung', _months(11, 15)), DoseSpec('2. Impfung', _months(15, 24), minIntervalDays: 28)],
    catchUpUntil: const AgeOffset.years(18),
    glossaryKey: 'varizellen',
  ),
  VaccineSeries(
    id: 'tdap_1',
    title: 'Tdap-Auffrischung',
    vaccine: Vaccines.tdap,
    antigens: const [Antigens.tetanus, Antigens.diphtheria, Antigens.pertussis],
    doses: [DoseSpec('Auffrischung', _years(5, 7))],
    countsFrom: const AgeOffset.years(4),
    catchUpUntil: const AgeOffset.years(9),
    glossaryKey: 'auffrischimpfung',
  ),
  VaccineSeries(
    id: 'tdap_ipv',
    title: 'Tdap-IPV-Auffrischung',
    vaccine: Vaccines.tdapIpv,
    antigens: const [Antigens.tetanus, Antigens.diphtheria, Antigens.pertussis, Antigens.polio],
    doses: [DoseSpec('Auffrischung', _years(9, 17))],
    countsFrom: const AgeOffset.years(8),
    catchUpUntil: const AgeOffset.years(18),
    glossaryKey: 'auffrischimpfung',
  ),
  VaccineSeries(
    id: 'hpv',
    title: 'HPV',
    vaccine: Vaccines.hpv,
    antigens: const [Antigens.hpv],
    doses: [DoseSpec('1. Impfung', _years(9, 15)), DoseSpec('2. Impfung', _years(9, 15), minIntervalDays: 150)],
    countsFrom: const AgeOffset.years(9),
    catchUpUntil: const AgeOffset.years(18),
    note: 'Wer erst ab 15 Jahren beginnt oder weniger als 5 Monate Abstand hat, braucht eine 3. Impfung.',
    glossaryKey: 'hpv',
  ),
  VaccineSeries(
    id: 'menacwy',
    title: 'Meningokokken ACWY',
    vaccine: Vaccines.menacwy,
    antigens: const [Antigens.menacwy],
    doses: [DoseSpec('Einmalige Impfung', _years(12, 15))],
    countsFrom: const AgeOffset.years(10),
    catchUpUntil: const AgeOffset.years(25),
    note: 'Seit 2026 für alle Jugendlichen; ersetzt die frühere MenC-Impfung im Kleinkindalter.',
    glossaryKey: 'meningokokken_acwy',
  ),
];
