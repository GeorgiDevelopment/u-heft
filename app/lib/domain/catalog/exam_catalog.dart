import 'package:uheft/domain/time/age_window.dart';

export 'package:uheft/domain/time/age_window.dart';

/// Ärztliche (U), zahnärztliche (Z) oder spezielle Früherkennung sowie die
/// Jugendgesundheitsuntersuchung (J1, nicht im gelben Heft).
/// Reihenfolge ist relevant: `ScheduleCalculator.nextRelevant` nutzt sie bei Gleichstand.
enum ExamKind { pediatric, dental, screening, youth }

/// Welche Ergebnisfelder die Ergebnisseite einer Untersuchung hat.
class ResultSpec {
  const new({
    this.weight = false,
    this.weightInKg = false,
    this.length = false,
    this.headCircumference = false,
    this.bmi = false,
    this.developmentAssessment = false,
    this.vaccinationCheck = false,
    this.vitaminK = false,
    this.checks = const [],
  });

  final bool weight;
  final bool weightInKg;
  final bool length;
  final bool headCircumference;
  final bool bmi;
  final bool developmentAssessment;
  final bool vaccinationCheck;
  final bool vitaminK;

  /// „Prüfung, Aufklärung und ggf. Veranlassung der Durchführung von: …“
  final List<String> checks;

  bool get hasMeasurements => weight || length || headCircumference;
}

class ExamDefinition {
  const new({
    required this.id,
    required this.kind,
    required this.title,
    required this.periodLabel,
    required this.window,
    required this.summary,
    required this.focus,
    this.tolerance,
    this.results = const ResultSpec(),
    this.tip,
    this.article = 'die',
  });

  /// Stabile ID: `U1` … `U9`, `U7a`, `Z1` … `Z6`, `S_…` für Screenings, `J1`.
  final String id;
  final ExamKind kind;

  /// Kurzname wie im Heft, z. B. „U4“ oder „Hörscreening“.
  final String title;

  /// Bestimmter Artikel zu [title]: „die U4“, „das Hörscreening“.
  final String article;

  /// Zeitraum wie im Heft, z. B. „3.–4. Lebensmonat“.
  final String periodLabel;

  /// Empfohlenes Zeitfenster laut Heft.
  final AgeWindow window;

  /// Toleranzgrenzen laut Kinder-Richtlinie – danach gilt die Untersuchung
  /// als verpasst. `null` = gleich dem Zeitfenster.
  final AgeWindow? tolerance;

  /// Elterninfo in eigenen Worten (sinngemäß nach dem Heft).
  final String summary;

  /// „Darauf achtet die Ärztin/der Arzt“ – Stichpunkte.
  final List<String> focus;

  /// Optionaler Hinweis zur Vorbereitung.
  final String? tip;
  final ResultSpec results;

  AgeWindow get effectiveTolerance => tolerance ?? window;

  bool get isScreening => kind == ExamKind.screening;

  /// Findet in der Kinderarztpraxis statt, Impfungen lassen sich also am selben Termin mitnehmen – anders als beim
  /// Zahnarzt oder bei Screenings.
  bool get allowsVaccination => kind == ExamKind.pediatric || kind == ExamKind.youth;

  /// Gesamtergebnis „Keine Auffälligkeiten / Auffälligkeiten“ – alle Untersuchungen im Heft, auch Screenings.
  bool get hasOverallResult => inBooklet;

  /// Steht im gelben Heft (Formular, Heftseiten, Teilnahmekarte). Die J1 nicht:
  /// Befunde bleiben in der Praxis, die App führt nur Termin und Status.
  bool get inBooklet => kind != ExamKind.youth;
}

const _bring = 'Bring das gelbe Heft und den Impfpass mit und notiere dir vorher deine Fragen.';

/// Alle Untersuchungen des Hefts (Stand Juni 2026) in Heft-Reihenfolge, danach die J1.
const List<ExamDefinition> examCatalog = [
  ExamDefinition(
    id: 'U1',
    kind: ExamKind.pediatric,
    title: 'U1',
    periodLabel: 'direkt nach der Geburt',
    window: AgeWindow(AgeOffset.days(0), AgeOffset.days(1)),
    summary:
        'Die erste Untersuchung direkt nach der Geburt. Es wird geprüft, ob dein Baby '
        'die Geburt gut überstanden hat und ob sofort etwas behandelt werden muss.',
    focus: [
      'Apgar-Wert nach 5 und 10 Minuten (Atmung, Herzschlag, Hautfarbe, Muskelspannung, Reflexe)',
      'Säurewert des Nabelschnurbluts',
      'Gewicht und Länge, äußerlich sichtbare Fehlbildungen',
      'Vitamin K gegen Blutungen',
    ],
    results: ResultSpec(weight: true, length: true, vitaminK: true),
  ),
  ExamDefinition(
    id: 'S_PULSOXY',
    kind: ExamKind.screening,
    title: 'Pulsoxymetrie',
    periodLabel: '24.–48. Lebensstunde',
    window: AgeWindow(AgeOffset.days(1), AgeOffset.days(2)),
    tolerance: AgeWindow(AgeOffset.days(1), AgeOffset.days(10)),
    summary:
        'Ein kleiner Sensor am Fuß misst den Sauerstoff im Blut. So lassen sich '
        'schwere angeborene Herzfehler früh entdecken. Die Messung tut nicht weh.',
    focus: ['Sauerstoffsättigung am Fuß', 'bei Bedarf Kontrollmessung'],
  ),
  ExamDefinition(
    id: 'S_NBS',
    kind: ExamKind.screening,
    title: 'Neugeborenen-Screening',
    article: 'das',
    periodLabel: '36.–72. Lebensstunde',
    window: AgeWindow(AgeOffset.days(1), AgeOffset.days(3)),
    tolerance: AgeWindow(AgeOffset.days(1), AgeOffset.days(10)),
    summary:
        'Aus wenigen Tropfen Blut wird auf seltene, aber gut behandelbare angeborene '
        'Stoffwechsel- und Hormonerkrankungen getestet.',
    focus: ['Blutabnahme aus der Ferse', 'Zweitabnahme bei sehr früher Abnahme oder Frühgeburt'],
  ),
  ExamDefinition(
    id: 'S_CF',
    kind: ExamKind.screening,
    title: 'Mukoviszidose-Screening',
    article: 'das',
    periodLabel: '36.–72. Lebensstunde',
    window: AgeWindow(AgeOffset.days(1), AgeOffset.days(3)),
    tolerance: AgeWindow(AgeOffset.days(1), AgeOffset.days(28)),
    summary:
        'Meist aus derselben Blutprobe wie das Neugeborenen-Screening. Es sucht nach '
        'Hinweisen auf Mukoviszidose, damit früh behandelt werden kann.',
    focus: ['meist gemeinsame Blutabnahme mit dem Neugeborenen-Screening'],
  ),
  ExamDefinition(
    id: 'S_HEARING',
    kind: ExamKind.screening,
    title: 'Hörscreening',
    article: 'das',
    periodLabel: 'bis 72. Lebensstunde',
    window: AgeWindow(AgeOffset.days(0), AgeOffset.days(3)),
    tolerance: AgeWindow(AgeOffset.days(0), AgeOffset.days(10)),
    summary:
        'Ein schmerzloser Test, meist während dein Baby schläft. Er zeigt, ob beide Ohren '
        'normal hören. Ein auffälliges Ergebnis wird mit einem zweiten Test kontrolliert.',
    focus: ['Messung mit TEOAE oder AABR an beiden Ohren', 'Kontrolle bis zur U2 bei auffälligem Erstbefund'],
  ),
  ExamDefinition(
    id: 'U2',
    kind: ExamKind.pediatric,
    title: 'U2',
    periodLabel: '3.–10. Lebenstag',
    window: AgeWindow(AgeOffset.days(2), AgeOffset.days(10)),
    tolerance: AgeWindow(AgeOffset.days(2), AgeOffset.days(14)),
    summary:
        'Eine gründliche körperliche Untersuchung in den ersten Lebenstagen – in der Klinik '
        'oder bei deiner Kinderarztpraxis. Fehlende Screenings werden jetzt nachgeholt.',
    focus: [
      'Herz, Lunge, Bauch, Geschlechtsorgane, Haut und Sinnesorgane',
      'behandlungsbedürftige Gelbsucht – die Stuhlfarbkarte im Heft hilft dir, die Stuhlfarbe zu beobachten',
      'Vitamin K, Beratung zu Vitamin D und Fluorid',
      'Stillen, Ernährung und sicherer Schlaf',
    ],
    tip: 'Ist dir etwas Ungewöhnliches aufgefallen? Schreib es dir vorher auf.',
    results: ResultSpec(
      weight: true,
      length: true,
      headCircumference: true,
      vitaminK: true,
      checks: [
        'Pulsoxymetrie-Screening',
        'Erweitertes Neugeborenen-Screening',
        'Screening auf Mukoviszidose',
        'Neugeborenen-Hörscreening',
        'Hüftscreening (nur bei Risikofaktoren)',
      ],
    ),
  ),
  ExamDefinition(
    id: 'U3',
    kind: ExamKind.pediatric,
    title: 'U3',
    periodLabel: '4.–5. Lebenswoche',
    window: AgeWindow(AgeOffset.days(21), AgeOffset.days(35)),
    tolerance: AgeWindow(AgeOffset.days(14), AgeOffset.days(56)),
    summary:
        'Dein Baby ist etwa einen Monat alt. Neben der körperlichen Untersuchung werden die '
        'Hüftgelenke per Ultraschall geprüft. Du wirst ausführlich zu Impfungen beraten.',
    focus: [
      'erste Entwicklungsschritte: Kopf halten, Hände öffnen, Gesichter anschauen',
      'Ultraschall der Hüfte',
      'Trinken, Verdauung, Schlaf, viel Schreien',
      'Impfberatung – die ersten Impfungen sind mit 6 Wochen möglich',
    ],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      length: true,
      headCircumference: true,
      developmentAssessment: true,
      vitaminK: true,
      checks: [
        'Erweitertes Neugeborenen-Screening',
        'Screening auf Mukoviszidose',
        'Hüftscreening',
        'Neugeborenen-Hörscreening',
      ],
    ),
  ),
  ExamDefinition(
    id: 'S_HIP',
    kind: ExamKind.screening,
    title: 'Hüftscreening',
    article: 'das',
    periodLabel: '4.–5. Lebenswoche',
    window: AgeWindow(AgeOffset.days(21), AgeOffset.days(35)),
    tolerance: AgeWindow(AgeOffset.days(14), AgeOffset.days(56)),
    summary:
        'Eine Ultraschalluntersuchung beider Hüftgelenke. Früh erkannte Fehlstellungen '
        'lassen sich meist einfach und vollständig behandeln.',
    focus: ['Hüfttyp nach Graf für links und rechts', 'bei Bedarf Kontrolle oder Behandlung'],
  ),
  ExamDefinition(
    id: 'U4',
    kind: ExamKind.pediatric,
    title: 'U4',
    periodLabel: '3.–4. Lebensmonat',
    window: AgeWindow(AgeOffset.months(2), AgeOffset.months(4)),
    tolerance: AgeWindow(AgeOffset.months(1), AgeOffset(months: 4, days: 15)),
    summary:
        'Dein Baby wird aktiver, greift nach Dingen und lächelt. Geprüft wird, ob es sich '
        'altersgerecht entwickelt, gut hört und sieht. Jetzt stehen Impfungen an.',
    focus: [
      'Bewegung, Hören und Sehen, Kontakt zu dir',
      'Größe der Fontanelle',
      'Ernährung, Verdauung, sicherer Schlaf, Unfallverhütung',
      'Sprachförderung durch Sprechen und Singen',
    ],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      length: true,
      headCircumference: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'Z1',
    kind: ExamKind.dental,
    title: 'Z1',
    periodLabel: '6.–9. Lebensmonat',
    window: AgeWindow(AgeOffset.months(5), AgeOffset.months(9)),
    summary:
        'Die erste Untersuchung in der Zahnarztpraxis – meist kurz nach dem ersten Zahn. '
        'Du lernst, wie du die Zähne deines Babys richtig putzt.',
    focus: ['erste Zähne, Zahnfleisch', 'Ernährung und Nuckelflasche', 'Zähneputzen und Fluorid'],
  ),
  ExamDefinition(
    id: 'U5',
    kind: ExamKind.pediatric,
    title: 'U5',
    periodLabel: '6.–7. Lebensmonat',
    window: AgeWindow(AgeOffset.months(5), AgeOffset.months(7)),
    tolerance: AgeWindow(AgeOffset.months(4), AgeOffset.months(8)),
    summary:
        'Dein Baby dreht sich, greift gezielt und plappert. Bewegung, Sehen, Hören und '
        'die Beziehung zu dir stehen im Mittelpunkt. Impfungen werden vervollständigt.',
    focus: [
      'Drehen, Greifen, erste Laute',
      'Sehen und Hören',
      'Beikost, Zahnpflege ab dem ersten Zahn, Unfallverhütung',
    ],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      length: true,
      headCircumference: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'U6',
    kind: ExamKind.pediatric,
    title: 'U6',
    periodLabel: '10.–12. Lebensmonat',
    window: AgeWindow(AgeOffset.months(9), AgeOffset.months(12)),
    tolerance: AgeWindow(AgeOffset.months(8), AgeOffset.months(14)),
    summary:
        'Rund um den ersten Geburtstag: Krabbeln, Hochziehen, erste Silben. '
        'Geprüft werden Bewegung, Sprache und Sehen. Impfungen werden besprochen.',
    focus: [
      'Sitzen, Krabbeln, Stehen mit Festhalten',
      'Sehtest (Brückner-Test), erste Silben',
      'Ernährung, Zahnpflege, Unfallverhütung, Medien',
    ],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      length: true,
      headCircumference: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'Z2',
    kind: ExamKind.dental,
    title: 'Z2',
    periodLabel: '10.–20. Lebensmonat',
    window: AgeWindow(AgeOffset.months(9), AgeOffset.months(20)),
    summary:
        'Zahnärztliche Kontrolle der Milchzähne. Es wird nach Karies geschaut und '
        'du bekommst Tipps zu Ernährung und Zähneputzen.',
    focus: ['Milchzähne und Zahnfleisch', 'Karies-Risiko', 'Fluorid-Zahnpasta'],
  ),
  ExamDefinition(
    id: 'U7',
    kind: ExamKind.pediatric,
    title: 'U7',
    periodLabel: '21.–24. Lebensmonat',
    window: AgeWindow(AgeOffset.months(20), AgeOffset.months(24)),
    tolerance: AgeWindow(AgeOffset.months(19), AgeOffset.months(27)),
    summary:
        'Dein Kind läuft sicher und spricht erste Wörter. Geprüft werden Bewegung, Sprache, '
        'Sehen und Verhalten. Ab jetzt wird auch der BMI bestimmt.',
    focus: [
      'Laufen, Treppensteigen, Feinmotorik',
      'Wortschatz und Sprachverständnis',
      'Sehen, Zähne, Impfstatus',
      'Ernährung, Bewegung, Unfallverhütung',
    ],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      weightInKg: true,
      length: true,
      headCircumference: true,
      bmi: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'Z3',
    kind: ExamKind.dental,
    title: 'Z3',
    periodLabel: '21.–33. Lebensmonat',
    window: AgeWindow(AgeOffset.months(20), AgeOffset.months(33)),
    summary: 'Kontrolle der Milchzähne, Karies-Vorsorge und Tipps zur Mundpflege.',
    focus: ['Milchzähne', 'Fluoridlack bei Bedarf', 'Ernährung und Zähneputzen'],
  ),
  ExamDefinition(
    id: 'U7a',
    kind: ExamKind.pediatric,
    title: 'U7a',
    periodLabel: '34.–36. Lebensmonat',
    window: AgeWindow(AgeOffset.months(33), AgeOffset.months(36)),
    tolerance: AgeWindow(AgeOffset.months(32), AgeOffset.months(38)),
    summary:
        'Mit etwa drei Jahren spricht dein Kind in Sätzen und spielt mit anderen. '
        'Besonders wichtig sind jetzt Sprache und ein ausführlicher Sehtest.',
    focus: ['Sprachentwicklung', 'Sehtest für jedes Auge einzeln', 'Zähne und Kiefer', 'Ernährung, Bewegung, Medien'],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      weightInKg: true,
      length: true,
      bmi: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'Z4',
    kind: ExamKind.dental,
    title: 'Z4',
    periodLabel: '34.–48. Lebensmonat',
    window: AgeWindow(AgeOffset.months(33), AgeOffset.months(48)),
    summary: 'Zahnärztliche Kontrolle mit Beratung zu Ernährung, Gewohnheiten und Zähneputzen.',
    focus: ['Milchzähne', 'Gewohnheiten wie Daumenlutschen oder Schnuller', 'Fluorid'],
  ),
  ExamDefinition(
    id: 'U8',
    kind: ExamKind.pediatric,
    title: 'U8',
    periodLabel: '46.–48. Lebensmonat',
    window: AgeWindow(AgeOffset.months(45), AgeOffset.months(48)),
    tolerance: AgeWindow(AgeOffset.months(42), AgeOffset.months(50)),
    summary:
        'Mit etwa vier Jahren: Wie steht es um Bewegung, Sprache, Sehen und Hören? '
        'Auch das Verhalten und der Umgang mit anderen Kindern werden besprochen.',
    focus: [
      'Geschicklichkeit und Gleichgewicht',
      'Seh- und Hörtest',
      'Sprache und Verhalten',
      'Urin, Blutdruck nach Bedarf',
    ],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      weightInKg: true,
      length: true,
      bmi: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'Z5',
    kind: ExamKind.dental,
    title: 'Z5',
    periodLabel: '49.–60. Lebensmonat',
    window: AgeWindow(AgeOffset.months(48), AgeOffset.months(60)),
    summary: 'Kontrolle der Milchzähne und Vorbereitung auf die bleibenden Zähne.',
    focus: ['Milchzähne', 'Mundhygiene', 'Fluorid'],
  ),
  ExamDefinition(
    id: 'U9',
    kind: ExamKind.pediatric,
    title: 'U9',
    periodLabel: '60.–64. Lebensmonat',
    window: AgeWindow(AgeOffset.months(59), AgeOffset.months(64)),
    tolerance: AgeWindow(AgeOffset.months(57), AgeOffset.months(66)),
    summary:
        'Die letzte U vor der Einschulung. Geprüft wird, ob dein Kind gut auf die Schule '
        'vorbereitet ist: Bewegung, Sprache, Sehen, Hören und Konzentration.',
    focus: ['Motorik und Koordination', 'Sprache und Aussprache', 'Seh- und Hörtest', 'Impfstatus vor der Schule'],
    tip: _bring,
    results: ResultSpec(
      weight: true,
      weightInKg: true,
      length: true,
      bmi: true,
      developmentAssessment: true,
      vaccinationCheck: true,
    ),
  ),
  ExamDefinition(
    id: 'Z6',
    kind: ExamKind.dental,
    title: 'Z6',
    periodLabel: '61.–72. Lebensmonat',
    window: AgeWindow(AgeOffset.months(60), AgeOffset.months(72)),
    summary:
        'Die letzte zahnärztliche Früherkennung im Heft. Die ersten bleibenden Backenzähne '
        'kommen bald – sie brauchen besonders gute Pflege.',
    focus: ['Milchzähne und erste bleibende Zähne', 'Zahnpasta mit mehr Fluorid ab 6 Jahren'],
  ),
  // Jugendgesundheitsuntersuchungs-Richtlinie: zwischen vollendetem 13. und
  // vollendetem 14. Lebensjahr, Toleranz jeweils 12 Monate davor und danach.
  ExamDefinition(
    id: 'J1',
    kind: ExamKind.youth,
    title: 'J1',
    periodLabel: '13–14 Jahre',
    window: AgeWindow(AgeOffset.years(13), AgeOffset.years(14)),
    tolerance: AgeWindow(AgeOffset.years(12), AgeOffset.years(15)),
    summary:
        'Die Jugendgesundheitsuntersuchung – nicht mehr im gelben Heft, aber eine Leistung der Krankenkasse. '
        'Es geht um körperliche Entwicklung und Pubertät, Impfungen und auf Wunsch um Themen wie Schule, '
        'Stimmung, Ernährung oder Medien. Ein Teil des Gesprächs kann ohne Eltern stattfinden.',
    focus: [
      'Größe, Gewicht und Blutdruck',
      'Körperliche Entwicklung und Pubertät',
      'Impfstatus (z. B. HPV, Auffrischungen)',
      'Gespräch über Gesundheit und Alltag – auch ohne Eltern',
    ],
    tip: 'Versichertenkarte und Impfpass mitnehmen. Fragen kann dein Kind auch selbst vorher aufschreiben.',
  ),
];

final Map<String, ExamDefinition> examById = {for (final e in examCatalog) e.id: e};

ExamDefinition examDefinition(String id) {
  final def = examById[id];
  if (def == null) throw ArgumentError.value(id, 'id', 'Unbekannte Untersuchung');
  return def;
}
