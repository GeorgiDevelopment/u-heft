// Formularkatalog des gelben Kinderuntersuchungshefts (G-BA, Stand Juni 2026).
//
// Item-IDs sind stabil und werden in der Datenbank gespeichert – niemals
// umbenennen, nur neue hinzufügen. Die Ergebnisseiten (Körpermaße,
// Gesamtergebnis, Impfstatus, Termine) und das Zahnschema werden separat
// modelliert.
import 'package:uheft/domain/catalog/catalog_types.dart';

/// Alle Formularabschnitte je Untersuchung (Schlüssel wie im Heft).
const Map<String, List<FormSection>> examForms = {
  'U1': _u1,
  'U2': _u2,
  'U3': _u3,
  'U4': _u4,
  'U5': _u5,
  'U6': _u6,
  'U7': _u7,
  'U7a': _u7a,
  'U8': _u8,
  'U9': _u9,
  'Z1': _z1,
  'Z2': _z2,
  'Z3': _z3,
  'Z4': _z4,
  'Z5': _z5,
  'Z6': _z6,
  'S_PULSOXY': _sPulsoxy,
  'S_NBS': _sNbs,
  'S_CF': _sCf,
  'S_HEARING': _sHearing,
  'S_HIP': _sHip,
};

/// Felder, die das Heft doppelt führt und die App an anderer Stelle erfasst:
/// Vitamin K, Gewicht und Länge der U1 auf der Ergebnisseite, die Bemerkungen
/// der Zahnarzt-Untersuchungen im allgemeinen Feld „Bemerkungen“. Sie werden
/// in Eingabe, Ergebnisansicht und PDF ausgeblendet; die IDs bleiben gültig.
const Set<String> supersededFormItems = {
  'u1.other.vitamin_k.given',
  'u1.exam.findings.weight',
  'u1.exam.findings.length',
  'z1.measures.remarks',
  'z2.measures.remarks',
  'z3.measures.remarks',
  'z4.measures.remarks',
  'z5.measures.remarks',
  'z6.measures.remarks',
};

final _visibleForms = <String, List<FormSection>>{};

/// Formular einer Untersuchung ohne [supersededFormItems]; leere Gruppen und
/// Abschnitte entfallen.
List<FormSection> visibleForm(String examId) => _visibleForms.putIfAbsent(examId, () {
  final result = <FormSection>[];
  for (final s in examForms[examId] ?? const <FormSection>[]) {
    final groups = [
      for (final g in s.groups)
        if (g.items.where((i) => !supersededFormItems.contains(i.id)).toList() case final items when items.isNotEmpty)
          FormGroup(g.id, g.title, items),
    ];
    if (groups.isEmpty) continue;
    result.add(FormSection(id: s.id, title: s.title, kind: s.kind, instruction: s.instruction, groups: groups));
  }
  return List.unmodifiable(result);
});

const List<FormSection> _u1 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('pregnancy', 'Schwangerschaftsanamnese', [
        FormItem('u1.anam.pregnancy.diabetes', 'Diabetes mellitus', kind: ItemKind.flag),
        FormItem(
          'u1.anam.pregnancy.gestational_diabetes',
          'Gestationsdiabetes',
          kind: ItemKind.flag,
          glossaryKey: 'gestationsdiabetes',
        ),
        FormItem('u1.anam.pregnancy.long_term_medication', 'Dauermedikation', kind: ItemKind.flag),
        FormItem(
          'u1.anam.pregnancy.infections',
          'akute oder chronische Infektionen in der Schwangerschaft',
          kind: ItemKind.flag,
        ),
        FormItem(
          'u1.anam.pregnancy.antibody_screen',
          'Antikörper-Suchtest positiv',
          kind: ItemKind.flag,
          glossaryKey: 'antikoerper_suchtest',
        ),
        FormItem(
          'u1.anam.pregnancy.gbs',
          'B-Streptokokken-Status der Mutter positiv',
          kind: ItemKind.flag,
          glossaryKey: 'b_streptokokken',
        ),
        FormItem('u1.anam.pregnancy.multiple', 'Mehrlingsschwangerschaft', kind: ItemKind.flag),
        FormItem(
          'u1.anam.pregnancy.polyhydramnios',
          '(Poly-)Hydramnion',
          kind: ItemKind.flag,
          glossaryKey: 'hydramnion',
        ),
        FormItem(
          'u1.anam.pregnancy.oligohydramnios',
          'Oligohydramnion',
          kind: ItemKind.flag,
          glossaryKey: 'oligohydramnion',
        ),
        FormItem('u1.anam.pregnancy.psychological_stress', 'besondere psychische Belastungen', kind: ItemKind.flag),
        FormItem('u1.anam.pregnancy.social_stress', 'besondere soziale Belastungen', kind: ItemKind.flag),
        FormItem('u1.anam.pregnancy.abuse', 'Abusus', kind: ItemKind.flag, glossaryKey: 'abusus'),
      ]),
      FormGroup('birth', 'Geburtsanamnese', [
        FormItem('u1.anam.birth.date', 'Geburtsdatum', kind: ItemKind.date),
        FormItem('u1.anam.birth.time', 'Uhrzeit', kind: ItemKind.text, hint: '(hh:mm)'),
        FormItem('u1.anam.birth.ga_weeks', 'SSW (Wochen)', kind: ItemKind.number, unit: 'Wochen', glossaryKey: 'ssw'),
        FormItem('u1.anam.birth.ga_days', 'SSW (Tage)', kind: ItemKind.number, unit: 'Tage', glossaryKey: 'ssw'),
        FormItem(
          'u1.anam.birth.sex',
          'Geschlecht',
          kind: ItemKind.choice,
          options: ['männlich', 'weiblich', 'unbestimmt'],
        ),
        FormItem(
          'u1.anam.birth.mode',
          'Geburtsmodus',
          kind: ItemKind.choice,
          options: ['spontan', 'Sectio', 'vaginale Operation: Vakuum', 'vaginale Operation: Forceps'],
          glossaryKey: 'geburtsmodus',
        ),
        FormItem(
          'u1.anam.birth.presentation',
          'Kindslage',
          kind: ItemKind.choice,
          options: ['Schädellage', 'Beckenendlage', 'Querlage', 'andere'],
          glossaryKey: 'kindslage',
        ),
        FormItem('u1.anam.birth.presentation_other', 'Kindslage (andere)', kind: ItemKind.text),
        FormItem('u1.anam.birth.ph', 'pH-Wert (Nabelarterie)', kind: ItemKind.number, glossaryKey: 'ph_nabelarterie'),
        FormItem(
          'u1.anam.birth.base_excess',
          'Base excess',
          kind: ItemKind.number,
          unit: 'mmol/l',
          glossaryKey: 'base_excess',
        ),
      ]),
      FormGroup('prenatal', '', [
        FormItem(
          'u1.anam.prenatal.prenatal_findings',
          'Soweit vorhanden, Befunde einer pränatalen Diagnostik',
          kind: ItemKind.text,
          glossaryKey: 'praenataldiagnostik',
        ),
      ]),
      FormGroup('family', 'Familienanamnese', [
        FormItem(
          'u1.anam.family.family_history',
          'Familienanamnese',
          kind: ItemKind.text,
          hint: '(u. a. behandlungsbedürftige Hyperbilirubinämie bei einem vorausgegangenen Kind)',
          glossaryKey: 'hyperbilirubinaemie',
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Körperliche Untersuchung',
    kind: SectionKind.examination,
    groups: [
      FormGroup('findings', '', [
        FormItem('u1.exam.findings.apgar_5', 'Apgar-Wert 5‘', kind: ItemKind.number, glossaryKey: 'apgar'),
        FormItem('u1.exam.findings.apgar_10', 'Apgar-Wert 10‘', kind: ItemKind.number, glossaryKey: 'apgar'),
        FormItem('u1.exam.findings.weight', 'Körpergewicht', kind: ItemKind.number, unit: 'g'),
        FormItem('u1.exam.findings.length', 'Körperlänge', kind: ItemKind.number, unit: 'cm'),
        FormItem('u1.exam.findings.maturity', 'Reifezeichen', kind: ItemKind.text, glossaryKey: 'reifezeichen'),
        FormItem('u1.exam.findings.malformations', 'Fehlbildungen', kind: ItemKind.text),
        FormItem('u1.exam.findings.traumata', 'Traumata', kind: ItemKind.text),
        FormItem('u1.exam.findings.jaundice', 'Gelbsucht', kind: ItemKind.abnormality, glossaryKey: 'ikterus'),
        FormItem('u1.exam.findings.oedema', 'Ödeme', kind: ItemKind.abnormality, glossaryKey: 'oedem'),
      ]),
    ],
  ),
  FormSection(
    id: 'other',
    title: 'Sonstiges',
    kind: SectionKind.other,
    groups: [
      FormGroup('vitamin_k', 'Vitamin-K-Prophylaxe', [
        FormItem(
          'u1.other.vitamin_k.given',
          'Vitamin-K-Prophylaxe gegeben',
          kind: ItemKind.choice,
          options: ['ja', 'nein'],
          glossaryKey: 'vitamin_k',
        ),
        FormItem(
          'u1.other.vitamin_k.dose',
          'Dosis',
          kind: ItemKind.choice,
          options: ['2 mg oral', 'abweichende Dosis'],
        ),
        FormItem('u1.other.vitamin_k.dose_other', 'abweichende Dosis', kind: ItemKind.text),
      ]),
    ],
  ),
];

const List<FormSection> _u2 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u2.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen',
          kind: ItemKind.flag,
        ),
        FormItem('u2.anam.current.drinking', 'Schwierigkeiten beim Trinken, Schluckstörungen', kind: ItemKind.flag),
        FormItem(
          'u2.anam.current.stool_color',
          'Stuhlfarbe',
          kind: ItemKind.flag,
          hint: '(mit Stuhlfarbkarte erfragen)',
          glossaryKey: 'stuhlfarbkarte',
        ),
        FormItem('u2.anam.current.crying', 'auffälliges Schreien', kind: ItemKind.flag),
        FormItem(
          'u2.anam.current.hip_risk',
          'Risikofaktoren für Hüftdysplasie',
          kind: ItemKind.flag,
          glossaryKey: 'hueftdysplasie',
        ),
      ]),
      FormGroup('family', 'Familienanamnese', [
        FormItem(
          'u2.anam.family.eye_disease',
          'Augenerkrankungen',
          kind: ItemKind.flag,
          hint: '(z. B. Strabismus, Amblyopie, erbliche Augenkrankheit)',
          glossaryKey: 'strabismus_amblyopie',
        ),
        FormItem('u2.anam.family.hearing', 'angeborene Hörstörungen oder Ohrfehlbildungen', kind: ItemKind.flag),
        FormItem('u2.anam.family.immunodeficiency', 'Immundefekte', kind: ItemKind.flag, glossaryKey: 'immundefekt'),
        FormItem('u2.anam.family.hip_dysplasia', 'Hüftdysplasie', kind: ItemKind.flag, glossaryKey: 'hueftdysplasie'),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem(
          'u2.anam.social.social',
          'Sozialanamnese',
          kind: ItemKind.flag,
          hint: '(unter Berücksichtigung der Schwangerschafts- und Geburtsanamnese)',
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u2.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem('u2.exam.skin.cyanosis', 'Zyanose', kind: ItemKind.abnormality, glossaryKey: 'zyanose'),
        FormItem('u2.exam.skin.jaundice', 'Ikterus', kind: ItemKind.abnormality, glossaryKey: 'ikterus'),
        FormItem('u2.exam.skin.haemangioma', 'Hämangiome', kind: ItemKind.abnormality, glossaryKey: 'haemangiom'),
        FormItem(
          'u2.exam.skin.naevi',
          'Naevi und andere Pigmentanomalien',
          kind: ItemKind.abnormality,
          glossaryKey: 'naevi',
        ),
        FormItem('u2.exam.skin.oedema', 'Ödeme', kind: ItemKind.abnormality, glossaryKey: 'oedem'),
        FormItem(
          'u2.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem(
          'u2.exam.skin.hydration',
          'Hydratationszustand',
          kind: ItemKind.abnormality,
          glossaryKey: 'hydratation',
        ),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u2.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u2.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u2.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem('u2.exam.chest.retractions', 'Einziehungen', kind: ItemKind.abnormality, glossaryKey: 'einziehungen'),
        FormItem(
          'u2.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u2.exam.chest.clavicles',
          'Schlüsselbeine',
          kind: ItemKind.abnormality,
          glossaryKey: 'schluesselbeine',
        ),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u2.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u2.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u2.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u2.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
        FormItem(
          'u2.exam.heart.femoral_pulses',
          'Femoralispulse',
          kind: ItemKind.abnormality,
          glossaryKey: 'femoralispulse',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem('u2.exam.abdomen.anomalies', 'Anomalien', kind: ItemKind.abnormality),
        FormItem('u2.exam.abdomen.umbilical', 'Nabelveränderungen', kind: ItemKind.abnormality),
        FormItem(
          'u2.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u2.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('ears', 'Ohren', [
        FormItem(
          'u2.exam.ears.malformation',
          'Fehlbildungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Ohrfisteln, Anhängsel, Atresie)',
          glossaryKey: 'ohrfehlbildung',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u2.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u2.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u2.exam.musculo.spontaneous_motor',
          'Spontanmotorik',
          kind: ItemKind.abnormality,
          glossaryKey: 'spontanmotorik',
        ),
        FormItem('u2.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u2.exam.musculo.opisthotonus',
          'Opisthotonus',
          kind: ItemKind.abnormality,
          glossaryKey: 'opisthotonus',
        ),
        FormItem(
          'u2.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem('u2.exam.musculo.moro', 'Moro-Reaktion', kind: ItemKind.abnormality, glossaryKey: 'moro'),
        FormItem('u2.exam.musculo.galant', 'Galant-Reflex', kind: ItemKind.abnormality, glossaryKey: 'galant'),
        FormItem(
          'u2.exam.musculo.stepping',
          'Schreitautomatismus',
          kind: ItemKind.abnormality,
          glossaryKey: 'schreitautomatismus',
        ),
        FormItem(
          'u2.exam.musculo.fracture_signs',
          'klinische Frakturzeichen',
          kind: ItemKind.abnormality,
          glossaryKey: 'frakturzeichen',
        ),
      ]),
      FormGroup('head', 'Kopf', [
        FormItem('u2.exam.head.posture', 'Fehlhaltung', kind: ItemKind.abnormality),
        FormItem('u2.exam.head.dysmorphia', 'Dysmorphiezeichen', kind: ItemKind.abnormality, glossaryKey: 'dysmorphie'),
        FormItem('u2.exam.head.sutures', 'Schädelnähte', kind: ItemKind.abnormality, glossaryKey: 'schaedelnaehte'),
        FormItem(
          'u2.exam.head.cephalhematoma',
          'Kephalhämatom',
          kind: ItemKind.abnormality,
          glossaryKey: 'kephalhaematom',
        ),
        FormItem('u2.exam.head.fontanelle', 'Fontanellentonus', kind: ItemKind.abnormality, glossaryKey: 'fontanelle'),
        FormItem(
          'u2.exam.head.crepitatio',
          'Crepitatio capitis',
          kind: ItemKind.abnormality,
          glossaryKey: 'crepitatio_capitis',
        ),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem(
          'u2.exam.mouth.mucosa_ridge',
          'Auffälligkeiten der Schleimhaut und des Kieferkamms',
          kind: ItemKind.abnormality,
          glossaryKey: 'kieferkamm',
        ),
        FormItem(
          'u2.exam.mouth.jaw_palate',
          'Kiefer-Gaumenanomalie',
          kind: ItemKind.abnormality,
          glossaryKey: 'kiefer_gaumenanomalie',
        ),
        FormItem('u2.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem('u2.exam.mouth.tongue', 'abnorme Größe der Zunge', kind: ItemKind.abnormality),
        FormItem('u2.exam.mouth.nasal_obstruction', 'behinderte Nasenatmung', kind: ItemKind.abnormality),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u2.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          hint: '(z. B. Ptosis, Leukokorie, Bulbusgrößenauffälligkeiten, Kolobom)',
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u2.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u2.exam.eyes.transillumination',
          'Transilluminationsauffälligkeit bei Trübung der brechenden Medien',
          kind: ItemKind.abnormality,
          hint: 'Prüfung im durchfallenden Licht',
          glossaryKey: 'durchfallendes_licht',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u2.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u2.advice.topics.feeding', 'Stillen/Ernährung', kind: ItemKind.adviceTopic),
        FormItem(
          'u2.advice.topics.sids',
          'plötzlicher Kindstod',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'ploetzlicher_kindstod',
        ),
        FormItem(
          'u2.advice.topics.stool_card',
          'Stuhlfarbkarte',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'stuhlfarbkarte',
        ),
        FormItem(
          'u2.advice.topics.vitamin_k',
          'Vitamin-K-Prophylaxe prüfen und wenn nötig durchführen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'vitamin_k',
        ),
        FormItem(
          'u2.advice.topics.rickets_caries',
          'Information zu Rachitisprophylaxe mittels Vitamin D und Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'rachitis_karies_prophylaxe',
        ),
        FormItem(
          'u2.advice.topics.regional_support',
          'Informationen zu regionalen Unterstützungsangeboten',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Eltern-Kind-Hilfen, Frühe Hilfen)',
          glossaryKey: 'fruehe_hilfen',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u2.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u3 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u3.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle',
          kind: ItemKind.flag,
        ),
        FormItem(
          'u3.anam.current.drinking',
          'Schwierigkeiten beim Trinken, Schluckstörungen, keine altersgemäße Ernährung',
          kind: ItemKind.flag,
        ),
        FormItem('u3.anam.current.crying', 'auffälliges Schreien', kind: ItemKind.flag),
        FormItem(
          'u3.anam.current.stool_color',
          'Stuhlfarbe',
          kind: ItemKind.flag,
          hint: '(mit Stuhlfarbkarte erfragen)',
          glossaryKey: 'stuhlfarbkarte',
        ),
      ]),
      FormGroup('family', 'Familienanamnese', [
        FormItem(
          'u3.anam.family.eye_disease',
          'Augenerkrankungen',
          kind: ItemKind.flag,
          hint: '(z. B. Kindliche Katarakt, Strabismus, Amblyopie, erbliche Augenerkrankungen)',
          glossaryKey: 'strabismus_amblyopie',
        ),
        FormItem('u3.anam.family.hearing', 'angeborene Hörstörungen oder Ohrfehlbildungen', kind: ItemKind.flag),
        FormItem('u3.anam.family.immunodeficiency', 'Immundefekte', kind: ItemKind.flag, glossaryKey: 'immundefekt'),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u3.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u3.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u3.dev.gross_motor.milestone',
          'Kopf wird in schwebender Bauchlage für wenigstens 3 Sekunden gehalten. Kopf wird in Rumpfebene und in Rückenlage für 10 Sekunden in Mittelstellung gehalten.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u3.dev.fine_motor.milestone',
          'Hände werden spontan geöffnet, insgesamt sind die Hände noch eher geschlossen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u3.dev.perception.milestone',
          'Folgt mit den Augen einem Gegenstand nach beiden Seiten bis mindestens 45 Grad.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u3.dev.social.milestone',
          'Aufmerksames Schauen auf nahe Gesichter nächster Bindungspersonen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'interact',
    title: 'Beobachtung der Interaktion',
    kind: SectionKind.interaction,
    groups: [
      FormGroup('obs', '', [
        FormItem(
          'u3.interact.obs.mood',
          'Stimmung/Affekt',
          kind: ItemKind.abnormality,
          hint: 'Das Kind erscheint in Anwesenheit der primären Bezugsperson zufrieden und ausgeglichen. Es bleibt bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson in positiver Grundstimmung ausgeglichen, offen und zugewandt.',
        ),
        FormItem(
          'u3.interact.obs.contact',
          'Kontakt/Kommunikation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind reagiert bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson mit Lächeln, Wenden des Kopfes oder spontanem Körperkontakt.',
        ),
        FormItem(
          'u3.interact.obs.regulation',
          'Regulation/Stimulation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind lässt sich durch Wiegen, Singen oder Ansprache in kurzer Zeit von einer primären Bezugsperson beruhigen. Das Kind reagiert angemessen auf laute Geräusche, helles Licht und Berührung.',
        ),
      ]),
      FormGroup('notes', '', [
        FormItem('u3.interact.notes.notes', 'Hinweise auf Auffälligkeiten', kind: ItemKind.text),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u3.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem('u3.exam.skin.cyanosis', 'Zyanose', kind: ItemKind.abnormality, glossaryKey: 'zyanose'),
        FormItem('u3.exam.skin.jaundice', 'Ikterus', kind: ItemKind.abnormality, glossaryKey: 'ikterus'),
        FormItem('u3.exam.skin.haemangioma', 'Hämangiome', kind: ItemKind.abnormality, glossaryKey: 'haemangiom'),
        FormItem(
          'u3.exam.skin.naevi',
          'Naevi und andere Pigmentanomalien',
          kind: ItemKind.abnormality,
          glossaryKey: 'naevi',
        ),
        FormItem('u3.exam.skin.oedema', 'Ödeme', kind: ItemKind.abnormality, glossaryKey: 'oedem'),
        FormItem(
          'u3.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u3.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u3.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u3.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u3.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem('u3.exam.chest.retractions', 'Einziehungen', kind: ItemKind.abnormality, glossaryKey: 'einziehungen'),
        FormItem(
          'u3.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u3.exam.chest.clavicles',
          'Schlüsselbeine',
          kind: ItemKind.abnormality,
          glossaryKey: 'schluesselbeine',
        ),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u3.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u3.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u3.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u3.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
        FormItem(
          'u3.exam.heart.femoral_pulses',
          'Femoralispulse',
          kind: ItemKind.abnormality,
          glossaryKey: 'femoralispulse',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem('u3.exam.abdomen.anomalies', 'Anomalien', kind: ItemKind.abnormality),
        FormItem('u3.exam.abdomen.umbilical', 'Nabelveränderungen', kind: ItemKind.abnormality),
        FormItem(
          'u3.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u3.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('ears', 'Ohren', [
        FormItem(
          'u3.exam.ears.malformation',
          'Fehlbildungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Ohrfisteln, Anhängsel)',
          glossaryKey: 'ohrfehlbildung',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u3.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u3.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u3.exam.musculo.spontaneous_motor',
          'Spontanmotorik',
          kind: ItemKind.abnormality,
          glossaryKey: 'spontanmotorik',
        ),
        FormItem('u3.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u3.exam.musculo.opisthotonus',
          'Opisthotonus',
          kind: ItemKind.abnormality,
          glossaryKey: 'opisthotonus',
        ),
        FormItem(
          'u3.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem(
          'u3.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
        FormItem(
          'u3.exam.musculo.palmar_grasp',
          'Handgreifreflex',
          kind: ItemKind.abnormality,
          glossaryKey: 'greifreflex',
        ),
        FormItem('u3.exam.musculo.moro', 'Moro-Reaktion', kind: ItemKind.abnormality, glossaryKey: 'moro'),
        FormItem('u3.exam.musculo.sucking', 'Saugreflex', kind: ItemKind.abnormality, glossaryKey: 'saugreflex'),
        FormItem(
          'u3.exam.musculo.fracture_signs',
          'klinische Frakturzeichen',
          kind: ItemKind.abnormality,
          glossaryKey: 'frakturzeichen',
        ),
      ]),
      FormGroup('head', 'Kopf', [
        FormItem('u3.exam.head.posture', 'Fehlhaltung', kind: ItemKind.abnormality),
        FormItem('u3.exam.head.dysmorphia', 'Dysmorphiezeichen', kind: ItemKind.abnormality, glossaryKey: 'dysmorphie'),
        FormItem('u3.exam.head.sutures', 'Schädelnähte', kind: ItemKind.abnormality, glossaryKey: 'schaedelnaehte'),
        FormItem(
          'u3.exam.head.cephalhematoma',
          'Kephalhämatom',
          kind: ItemKind.abnormality,
          glossaryKey: 'kephalhaematom',
        ),
        FormItem('u3.exam.head.fontanelle', 'Fontanellentonus', kind: ItemKind.abnormality, glossaryKey: 'fontanelle'),
        FormItem(
          'u3.exam.head.crepitatio',
          'Crepitatio capitis',
          kind: ItemKind.abnormality,
          glossaryKey: 'crepitatio_capitis',
        ),
        FormItem(
          'u3.exam.head.positional_asymmetry',
          'lagebedingte Schädelasymmetrie',
          kind: ItemKind.abnormality,
          glossaryKey: 'lagebedingte_schaedelasymmetrie',
        ),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem(
          'u3.exam.mouth.mucosa_ridge',
          'Auffälligkeiten der Schleimhaut und des Kieferkamms',
          kind: ItemKind.abnormality,
          glossaryKey: 'kieferkamm',
        ),
        FormItem(
          'u3.exam.mouth.jaw_palate',
          'Kiefer-Gaumenanomalie',
          kind: ItemKind.abnormality,
          glossaryKey: 'kiefer_gaumenanomalie',
        ),
        FormItem('u3.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem('u3.exam.mouth.tongue', 'abnorme Größe der Zunge', kind: ItemKind.abnormality),
        FormItem('u3.exam.mouth.nasal_obstruction', 'behinderte Nasenatmung', kind: ItemKind.abnormality),
        FormItem(
          'u3.exam.mouth.orofacial_hypotonia',
          'orofacialer Hypotonus',
          kind: ItemKind.abnormality,
          glossaryKey: 'orofacialer_hypotonus',
        ),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u3.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          hint: '(z. B. Ptosis, Leukokorie, Bulbusgrößenauffälligkeiten, Kolobom)',
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u3.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u3.exam.eyes.transillumination',
          'Transilluminationsauffälligkeit bei Trübung der brechenden Medien',
          kind: ItemKind.abnormality,
          hint: 'Prüfung im durchfallenden Licht',
          glossaryKey: 'durchfallendes_licht',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u3.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem(
          'u3.advice.topics.sids',
          'plötzlicher Kindstod',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'ploetzlicher_kindstod',
        ),
        FormItem(
          'u3.advice.topics.stool_card',
          'Stuhlfarbkarte',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'stuhlfarbkarte',
        ),
        FormItem('u3.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem('u3.advice.topics.crying_baby', 'Umgang mit Schreibaby', kind: ItemKind.adviceTopic),
        FormItem(
          'u3.advice.topics.rickets_caries',
          'Rachitisprophylaxe mittels Vitamin D und Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'rachitis_karies_prophylaxe',
        ),
        FormItem(
          'u3.advice.topics.vitamin_k',
          'Vitamin-K-Prophylaxe prüfen und wenn nötig durchführen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'vitamin_k',
        ),
        FormItem('u3.advice.topics.feeding', 'Stillen/Ernährung/Mundhygiene', kind: ItemKind.adviceTopic),
        FormItem(
          'u3.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins',
          kind: ItemKind.adviceTopic,
        ),
        FormItem(
          'u3.advice.topics.regional_support',
          'Informationen zu regionalen Unterstützungsangeboten',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Eltern-Kind-Hilfen, Frühe Hilfen)',
          glossaryKey: 'fruehe_hilfen',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u3.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u4 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u4.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle',
          kind: ItemKind.flag,
        ),
        FormItem(
          'u4.anam.current.drinking',
          'Schwierigkeiten beim Trinken und Füttern, Erbrechen, Schluckstörungen',
          kind: ItemKind.flag,
        ),
        FormItem(
          'u4.anam.current.abnormal_stools',
          'abnorme Stühle (Stuhlfarbe mit Stuhlfarbkarte erfragen), Obstipation',
          kind: ItemKind.flag,
          glossaryKey: 'obstipation',
        ),
        FormItem('u4.anam.current.crying', 'auffälliges Schreien', kind: ItemKind.flag),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u4.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u4.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u4.dev.gross_motor.milestone',
          'Kräftiges alternierendes und beidseitiges Beugen und Strecken der Arme und Beine. Hält den Kopf in der Sitzhaltung aufrecht, mind. 30 Sekunden. Bauchlage wird toleriert, Abstützen auf den Unterarmen, der Kopf wird in der Bauchlage zwischen 40° und 90° mindestens eine Minute gehoben.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u4.dev.fine_motor.milestone',
          'Hände können spontan zur Körpermitte gebracht werden.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u4.dev.perception.milestone',
          'Fixiert ein bewegtes Gesicht und folgt ihm. Versucht durch Kopfdrehen, Quellen eines bekannten Geräusches zu sehen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u4.dev.social.milestone',
          'Kind freut sich über Zuwendung, Blickkontakt kann gehalten werden. Reaktion auf Ansprache, erwidert Lächeln einer Bezugsperson („soziales Lächeln“).',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'interact',
    title: 'Beobachtung der Interaktion',
    kind: SectionKind.interaction,
    groups: [
      FormGroup('obs', '', [
        FormItem(
          'u4.interact.obs.mood',
          'Stimmung/Affekt',
          kind: ItemKind.abnormality,
          hint: 'Das Kind erscheint in Anwesenheit der primären Bezugsperson zufrieden und ausgeglichen. Es bleibt bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson in positiver Grundstimmung ausgeglichen, offen und zugewandt.',
        ),
        FormItem(
          'u4.interact.obs.contact',
          'Kontakt/Kommunikation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind reagiert bei Ansprache oder nonverbaler Kommunikation der primären Bezugsperson mit Lächeln, Wenden des Kopfes oder spontanem Körperkontakt. Das Kind sendet selbst spontan deutliche Signale zur primären Bezugsperson und sucht mit Blick, Mimik, Gesten und Lauten Kontakt. Das Kind stellt in unbekannten Situationen Körper- oder Blickkontakt zur Rückversicherung zur primären Bezugsperson her.',
        ),
        FormItem(
          'u4.interact.obs.regulation',
          'Regulation/Stimulation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind lässt sich durch Wiegen, Singen oder Ansprache in kurzer Zeit von einer primären Bezugsperson beruhigen. Das Kind reagiert angemessen auf laute Geräusche, helles Licht und Berührung.',
        ),
      ]),
      FormGroup('notes', '', [
        FormItem('u4.interact.notes.notes', 'Hinweise auf Auffälligkeiten', kind: ItemKind.text),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u4.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem('u4.exam.skin.cyanosis', 'Zyanose', kind: ItemKind.abnormality, glossaryKey: 'zyanose'),
        FormItem('u4.exam.skin.jaundice', 'Ikterus', kind: ItemKind.abnormality, glossaryKey: 'ikterus'),
        FormItem('u4.exam.skin.haemangioma', 'Hämangiome', kind: ItemKind.abnormality, glossaryKey: 'haemangiom'),
        FormItem(
          'u4.exam.skin.naevi',
          'Naevi und andere Pigmentanomalien',
          kind: ItemKind.abnormality,
          glossaryKey: 'naevi',
        ),
        FormItem('u4.exam.skin.oedema', 'Ödeme', kind: ItemKind.abnormality, glossaryKey: 'oedem'),
        FormItem(
          'u4.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u4.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u4.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u4.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u4.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem('u4.exam.chest.retractions', 'Einziehungen', kind: ItemKind.abnormality, glossaryKey: 'einziehungen'),
        FormItem(
          'u4.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u4.exam.chest.clavicles',
          'Schlüsselbeine',
          kind: ItemKind.abnormality,
          glossaryKey: 'schluesselbeine',
        ),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u4.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u4.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u4.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u4.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
        FormItem(
          'u4.exam.heart.femoral_pulses',
          'Femoralispulse',
          kind: ItemKind.abnormality,
          glossaryKey: 'femoralispulse',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem('u4.exam.abdomen.anomalies', 'Anomalien', kind: ItemKind.abnormality),
        FormItem(
          'u4.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u4.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u4.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u4.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u4.exam.musculo.spontaneous_motor',
          'Spontanmotorik',
          kind: ItemKind.abnormality,
          glossaryKey: 'spontanmotorik',
        ),
        FormItem('u4.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u4.exam.musculo.opisthotonus',
          'Opisthotonus',
          kind: ItemKind.abnormality,
          glossaryKey: 'opisthotonus',
        ),
        FormItem(
          'u4.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem(
          'u4.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
        FormItem(
          'u4.exam.musculo.palmar_grasp',
          'Handgreifreflex',
          kind: ItemKind.abnormality,
          glossaryKey: 'greifreflex',
        ),
        FormItem(
          'u4.exam.musculo.plantar_grasp',
          'Fußgreifreflex',
          kind: ItemKind.abnormality,
          glossaryKey: 'greifreflex',
        ),
        FormItem(
          'u4.exam.musculo.newborn_reflexes',
          'Neugeborenenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'neugeborenenreflexe',
        ),
        FormItem(
          'u4.exam.musculo.fracture_signs',
          'klinische Frakturzeichen',
          kind: ItemKind.abnormality,
          glossaryKey: 'frakturzeichen',
        ),
      ]),
      FormGroup('head', 'Kopf', [
        FormItem('u4.exam.head.posture', 'Fehlhaltung', kind: ItemKind.abnormality),
        FormItem('u4.exam.head.dysmorphia', 'Dysmorphiezeichen', kind: ItemKind.abnormality, glossaryKey: 'dysmorphie'),
        FormItem('u4.exam.head.sutures', 'Schädelnähte', kind: ItemKind.abnormality, glossaryKey: 'schaedelnaehte'),
        FormItem(
          'u4.exam.head.cephalhematoma',
          'Kephalhämatom',
          kind: ItemKind.abnormality,
          glossaryKey: 'kephalhaematom',
        ),
        FormItem('u4.exam.head.fontanelle', 'Fontanellentonus', kind: ItemKind.abnormality, glossaryKey: 'fontanelle'),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem(
          'u4.exam.mouth.mucosa_ridge',
          'Auffälligkeiten der Schleimhaut und des Kieferkamms',
          kind: ItemKind.abnormality,
          glossaryKey: 'kieferkamm',
        ),
        FormItem(
          'u4.exam.mouth.jaw_palate',
          'Kiefer-Gaumenanomalie',
          kind: ItemKind.abnormality,
          glossaryKey: 'kiefer_gaumenanomalie',
        ),
        FormItem('u4.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem('u4.exam.mouth.tongue', 'abnorme Größe der Zunge', kind: ItemKind.abnormality),
        FormItem('u4.exam.mouth.nasal_obstruction', 'behinderte Nasenatmung', kind: ItemKind.abnormality),
        FormItem(
          'u4.exam.mouth.orofacial_hypotonia',
          'orofacialer Hypotonus',
          kind: ItemKind.abnormality,
          glossaryKey: 'orofacialer_hypotonus',
        ),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u4.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u4.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u4.exam.eyes.brueckner',
          'Brückner-Test: Transilluminationsunterschied',
          kind: ItemKind.abnormality,
          hint: '(z. B. bei Trübung der brechenden Medien, Strabismus, Anisometropie)',
          glossaryKey: 'brueckner_test',
        ),
        FormItem(
          'u4.exam.eyes.fixation',
          'Fixationsschwäche rechts/links',
          kind: ItemKind.abnormality,
          hint: 'Prüfung der Blickfolge mit einem geräuschlosen, das Kind interessierenden Objekt (z. B. Lichtquelle)',
          glossaryKey: 'fixationsschwaeche',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u4.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u4.advice.topics.feeding', 'Stillen/Ernährung/Mundgesundheit', kind: ItemKind.adviceTopic),
        FormItem(
          'u4.advice.topics.sids',
          'plötzlicher Kindstod',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'ploetzlicher_kindstod',
        ),
        FormItem('u4.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u4.advice.topics.crying_baby',
          'Umgang mit Schreibaby, Schlaf- und Essstörung',
          kind: ItemKind.adviceTopic,
        ),
        FormItem(
          'u4.advice.topics.language',
          'Sprachberatung: Förderung von „Muttersprache“ und deutscher Sprache',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem(
          'u4.advice.topics.rickets_caries',
          'Rachitisprophylaxe mittels Vitamin D und Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'rachitis_karies_prophylaxe',
        ),
        FormItem(
          'u4.advice.topics.regional_support',
          'Informationen zu regionalen Unterstützungsangeboten',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Eltern-Kind-Hilfen, Frühe Hilfen)',
          glossaryKey: 'fruehe_hilfen',
        ),
        FormItem(
          'u4.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend der Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u4.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u5 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u5.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle, schwere ungewöhnliche und häufige Infektionen',
          kind: ItemKind.flag,
        ),
        FormItem('u5.anam.current.eating', 'Essverhalten nicht altersgemäß', kind: ItemKind.flag),
        FormItem('u5.anam.current.abnormal_stools', 'abnorme Stühle', kind: ItemKind.flag),
        FormItem('u5.anam.current.crying', 'auffälliges Schreien', kind: ItemKind.flag),
        FormItem(
          'u5.anam.current.hearing',
          'Kann das Kind gut hören?',
          kind: ItemKind.flag,
          hint: '(Kind reagiert auf laute und leise Schallreize, wendet den Kopf zur Schallquelle)',
        ),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u5.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u5.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u5.dev.gross_motor.milestone',
          'Handstütz mit gestreckten Armen auf den Handflächen. Bei Traktionsreaktion Kopf symmetrisch in Verlängerung der Wirbelsäule und Beugung beider Arme. Federn mit den Beinen.',
          kind: ItemKind.milestoneNotMet,
          glossaryKey: 'traktionsreaktion',
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u5.dev.fine_motor.milestone',
          'Wechselt Spielzeug zwischen den Händen, palmares, radial betontes Greifen.',
          kind: ItemKind.milestoneNotMet,
          glossaryKey: 'palmares_greifen',
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u5.dev.perception.milestone',
          'Objekte, Spielzeuge werden mit beiden Händen ergriffen, in den Mund gesteckt, benagt, jedoch wenig intensiv betrachtet; (erkundet oral und manuell).',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('language', 'Sprache', [
        FormItem(
          'u5.dev.language.milestone',
          'Rhythmische Silbenketten (z. B. ge-ge-ge, mem-mem-mem, dei-dei-dei).',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u5.dev.social.milestone',
          'Lacht stimmhaft, wenn es geneckt wird. Benimmt sich gegen Bekannte und Unbekannte unterschiedlich. Freut sich beim Erscheinen eines anderen Kindes.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'interact',
    title: 'Beobachtung der Interaktion',
    kind: SectionKind.interaction,
    groups: [
      FormGroup('obs', '', [
        FormItem(
          'u5.interact.obs.mood',
          'Stimmung/Affekt',
          kind: ItemKind.abnormality,
          hint: 'Das Kind erscheint in Anwesenheit der primären Bezugsperson zufrieden und ausgeglichen. Es bleibt bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson in positiver Grundstimmung ausgeglichen, offen und zugewandt. Das Kind wirkt in Wiedervereinigungssituationen (nach kurzem Abwenden/kurzer Trennung) gelöst, erfreut und sucht sofort Blickkontakt zur primären Bezugsperson.',
        ),
        FormItem(
          'u5.interact.obs.contact',
          'Kontakt/Kommunikation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind reagiert bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson mit Lächeln, Wenden des Kopfes oder spontanem Körperkontakt. Das Kind sendet selbst spontan deutliche Signale zur primären Bezugsperson und sucht mit Blick, Mimik, Gesten und Lauten Kontakt. Das Kind stellt in unbekannten Situationen Körper- oder Blickkontakt zur Rückversicherung zur primären Bezugsperson her.',
        ),
        FormItem(
          'u5.interact.obs.regulation',
          'Regulation/Stimulation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind lässt sich durch Wiegen, Singen oder Ansprache in kurzer Zeit von einer primären Bezugsperson beruhigen. Das Kind geht auf ein Wechselspiel mit der primären Bezugsperson ein (z. B. mit Fingern oder mit Bauklötzen). Das Kind kann seine Gefühle meist selbst regulieren und leichte Enttäuschungen tolerieren. Das Kind reagiert angemessen auf laute Geräusche, helles Licht und Berührung.',
        ),
      ]),
      FormGroup('notes', '', [
        FormItem('u5.interact.notes.notes', 'Hinweise auf Auffälligkeiten', kind: ItemKind.text),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u5.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem(
          'u5.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u5.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u5.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u5.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u5.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem('u5.exam.chest.retractions', 'Einziehungen', kind: ItemKind.abnormality, glossaryKey: 'einziehungen'),
        FormItem(
          'u5.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem('u5.exam.abdomen.anomalies', 'Anomalien', kind: ItemKind.abnormality),
        FormItem(
          'u5.exam.abdomen.undescended_testis',
          'Hodenhochstand rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'hodenhochstand',
        ),
        FormItem(
          'u5.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u5.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u5.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u5.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u5.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u5.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
        FormItem(
          'u5.exam.heart.femoral_pulses',
          'Femoralispulse',
          kind: ItemKind.abnormality,
          glossaryKey: 'femoralispulse',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u5.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u5.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u5.exam.musculo.spontaneous_motor',
          'Spontanmotorik',
          kind: ItemKind.abnormality,
          glossaryKey: 'spontanmotorik',
        ),
        FormItem('u5.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u5.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem(
          'u5.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
        FormItem(
          'u5.exam.musculo.fracture_signs',
          'klinische Frakturzeichen',
          kind: ItemKind.abnormality,
          glossaryKey: 'frakturzeichen',
        ),
      ]),
      FormGroup('head', 'Kopf', [
        FormItem('u5.exam.head.posture', 'Fehlhaltung', kind: ItemKind.abnormality),
        FormItem('u5.exam.head.dysmorphia', 'Dysmorphiezeichen', kind: ItemKind.abnormality, glossaryKey: 'dysmorphie'),
        FormItem('u5.exam.head.sutures', 'Schädelnähte', kind: ItemKind.abnormality, glossaryKey: 'schaedelnaehte'),
        FormItem('u5.exam.head.fontanelle', 'Fontanellentonus', kind: ItemKind.abnormality, glossaryKey: 'fontanelle'),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem('u5.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem(
          'u5.exam.mouth.mouth_open',
          'fehlender Mundschluss',
          kind: ItemKind.abnormality,
          glossaryKey: 'mundschluss',
        ),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u5.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u5.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u5.exam.eyes.brueckner',
          'Brückner-Test: Transilluminationsunterschied',
          kind: ItemKind.abnormality,
          hint: '(z. B. bei Trübung der brechenden Medien, Strabismus, Anisometropie)',
          glossaryKey: 'brueckner_test',
        ),
        FormItem(
          'u5.exam.eyes.fixation',
          'Fixationsschwäche rechts/links',
          kind: ItemKind.abnormality,
          hint: 'Prüfung der Blickfolge mit einem geräuschlosen, das Kind interessierenden Objekt (z. B. Lichtquelle)',
          glossaryKey: 'fixationsschwaeche',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u5.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u5.advice.topics.feeding', 'Stillen/Ernährung', kind: ItemKind.adviceTopic),
        FormItem(
          'u5.advice.topics.sids',
          'plötzlicher Kindstod',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'ploetzlicher_kindstod',
        ),
        FormItem('u5.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u5.advice.topics.rickets_caries',
          'Rachitisprophylaxe mittels Vitamin D und Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'rachitis_karies_prophylaxe',
        ),
        FormItem('u5.advice.topics.addiction', 'Sucht', kind: ItemKind.adviceTopic),
        FormItem('u5.advice.topics.uv', 'UV-Schutz', kind: ItemKind.adviceTopic),
        FormItem(
          'u5.advice.topics.language',
          'Sprachberatung: Förderung von „Muttersprache“ und deutscher Sprache',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem(
          'u5.advice.topics.regional_support',
          'Informationen zu regionalen Unterstützungsangeboten',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Eltern-Kind-Hilfen, Frühe Hilfen)',
          glossaryKey: 'fruehe_hilfen',
        ),
        FormItem(
          'u5.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend der Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
        FormItem(
          'u5.advice.topics.oral_hygiene',
          'Hinweise zu Mundhygiene und zahnschonender Ernährung',
          kind: ItemKind.adviceTopic,
        ),
        FormItem(
          'u5.advice.topics.dentist_referral',
          'Verweis zur Zahnärztin oder zum Zahnarzt zur zahnärztlichen Früherkennungsuntersuchung',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'zahnaerztliche_frueherkennung',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u5.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u6 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u6.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle, schwere ungewöhnliche und häufige Infektionen',
          kind: ItemKind.flag,
        ),
        FormItem('u6.anam.current.eating', 'Essverhalten nicht altersgemäß', kind: ItemKind.flag),
        FormItem('u6.anam.current.abnormal_stools', 'abnorme Stühle', kind: ItemKind.flag),
        FormItem(
          'u6.anam.current.hearing',
          'Hörvermögen',
          kind: ItemKind.flag,
          hint: 'Reaktion auf leise/laute Schallreize, Kopf- bzw. Blickwendung zur Schallquelle',
        ),
        FormItem('u6.anam.current.snoring', 'regelmäßiges Schnarchen', kind: ItemKind.flag),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u6.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u6.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u6.dev.gross_motor.milestone',
          'Freies Sitzen mit geradem Rücken und sicherer Gleichgewichtskontrolle. Zieht sich in den Stand hoch und bleibt einige Sekunden stehen. Selbständiges, flüssiges Drehen von Rückenlage zu Bauchlage und zurück.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u6.dev.fine_motor.milestone',
          'Greift kleinen Gegenstand zwischen Daumen und gestrecktem Zeigefinger. Klopft 2 Würfel aneinander.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u6.dev.perception.milestone',
          'Gibt der Mutter oder dem Vater nach Aufforderung einen Gegenstand. Verfolgt den Zeigefinger in die gezeigte Richtung.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('language', 'Sprache', [
        FormItem(
          'u6.dev.language.milestone',
          'Spontane Äußerung von längeren Silbenketten. Produziert Doppelsilben (z. B. ba-ba, da-da). Ahmt Laute nach.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u6.dev.social.milestone',
          'Kann alleine aus der Flasche trinken, trinkt aus der Tasse, aus dem Becher mit etwas Hilfe. Das Kind kann zwischen fremden und bekannten Personen unterscheiden. Freut sich über andere Kinder.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'interact',
    title: 'Beobachtung der Interaktion',
    kind: SectionKind.interaction,
    groups: [
      FormGroup('obs', '', [
        FormItem(
          'u6.interact.obs.mood',
          'Stimmung/Affekt',
          kind: ItemKind.abnormality,
          hint: 'Das Kind erscheint in Anwesenheit der primären Bezugsperson zufrieden und ausgeglichen. Es bleibt bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson in positiver Grundstimmung ausgeglichen, offen und zugewandt. Das Kind wirkt in Wiedervereinigungssituationen (nach kurzem Abwenden/kurzer Trennung) gelöst, erfreut und sucht sofort Blickkontakt zur primären Bezugsperson.',
        ),
        FormItem(
          'u6.interact.obs.contact',
          'Kontakt/Kommunikation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind reagiert bei Ansprache oder nonverbaler Kommunikation durch die primäre Bezugsperson mit Lächeln, Wenden des Kopfes oder spontanem Körperkontakt. Das Kind sendet selbst spontan deutliche Signale zur primären Bezugsperson und sucht mit Blick, Mimik, Gesten und Lauten Kontakt. Das Kind stellt in unbekannten Situationen Körper- oder Blickkontakt zur Rückversicherung zur primären Bezugsperson her.',
        ),
        FormItem(
          'u6.interact.obs.regulation',
          'Regulation/Stimulation',
          kind: ItemKind.abnormality,
          hint: 'Das Kind lässt sich durch Wiegen, Singen oder Ansprache in kurzer Zeit von einer primären Bezugsperson beruhigen. Das Kind geht auf ein Wechselspiel mit der primären Bezugsperson ein (z. B. mit Fingern oder mit Bauklötzen). Das Kind kann seine Gefühle meist selbst regulieren und leichte Enttäuschungen tolerieren. Das Kind toleriert kurze Trennungen von der primären Bezugsperson. Das Kind reagiert angemessen auf laute Geräusche, helles Licht und Berührung.',
        ),
      ]),
      FormGroup('notes', '', [
        FormItem('u6.interact.notes.notes', 'Hinweise auf Auffälligkeiten', kind: ItemKind.text),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u6.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem(
          'u6.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u6.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u6.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u6.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u6.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem('u6.exam.chest.retractions', 'Einziehungen', kind: ItemKind.abnormality, glossaryKey: 'einziehungen'),
        FormItem(
          'u6.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u6.exam.chest.nipple_distance',
          'Mamillenabstand',
          kind: ItemKind.abnormality,
          glossaryKey: 'mamillenabstand',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem('u6.exam.abdomen.anomalies', 'Anomalien', kind: ItemKind.abnormality),
        FormItem(
          'u6.exam.abdomen.undescended_testis',
          'Hodenhochstand rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'hodenhochstand',
        ),
        FormItem(
          'u6.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u6.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u6.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u6.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u6.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u6.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
        FormItem(
          'u6.exam.heart.femoral_pulses',
          'Femoralispulse',
          kind: ItemKind.abnormality,
          glossaryKey: 'femoralispulse',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u6.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u6.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u6.exam.musculo.spontaneous_motor',
          'Spontanmotorik',
          kind: ItemKind.abnormality,
          glossaryKey: 'spontanmotorik',
        ),
        FormItem('u6.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u6.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem(
          'u6.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
      ]),
      FormGroup('head', 'Kopf', [
        FormItem('u6.exam.head.posture', 'Fehlhaltung', kind: ItemKind.abnormality),
        FormItem('u6.exam.head.dysmorphia', 'Dysmorphiezeichen', kind: ItemKind.abnormality, glossaryKey: 'dysmorphie'),
        FormItem('u6.exam.head.sutures', 'Schädelnähte', kind: ItemKind.abnormality, glossaryKey: 'schaedelnaehte'),
        FormItem('u6.exam.head.fontanelle', 'Fontanellentonus', kind: ItemKind.abnormality, glossaryKey: 'fontanelle'),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem('u6.exam.mouth.teeth_mucosa', 'Auffälligkeiten an Zähnen und Schleimhaut', kind: ItemKind.abnormality),
        FormItem('u6.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem('u6.exam.mouth.nasal_obstruction', 'behinderte Nasenatmung', kind: ItemKind.abnormality),
        FormItem(
          'u6.exam.mouth.mouth_open',
          'fehlender Mundschluss',
          kind: ItemKind.abnormality,
          glossaryKey: 'mundschluss',
        ),
        FormItem(
          'u6.exam.mouth.voice',
          'auffälliger Stimmklang',
          kind: ItemKind.abnormality,
          hint: '(z. B. Heiserkeit und Näseln)',
        ),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u6.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u6.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u6.exam.eyes.head_tilt',
          'Kopffehlhaltung',
          kind: ItemKind.abnormality,
          glossaryKey: 'kopffehlhaltung',
        ),
        FormItem(
          'u6.exam.eyes.brueckner',
          'Brückner-Test: Transilluminationsunterschied',
          kind: ItemKind.abnormality,
          hint: '(z. B. bei Trübung der brechenden Medien, Strabismus, Anisometropie)',
          glossaryKey: 'brueckner_test',
        ),
        FormItem(
          'u6.exam.eyes.fixation',
          'Fixationsschwäche rechts/links',
          kind: ItemKind.abnormality,
          hint: 'Prüfung der Blickfolge mit einem geräuschlosen, das Kind interessierenden Objekt (z. B. Lichtquelle)',
          glossaryKey: 'fixationsschwaeche',
        ),
        FormItem(
          'u6.exam.eyes.pupils',
          'Pupillenstatus: Vergleich Größe, Form, Lichtreaktion rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'pupillenstatus',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u6.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u6.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u6.advice.topics.language',
          'Sprachberatung: Förderung von „Muttersprache“ und deutscher Sprache',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem('u6.advice.topics.nutrition', 'Ernährung', kind: ItemKind.adviceTopic),
        FormItem(
          'u6.advice.topics.rickets_caries',
          'Rachitisprophylaxe mittels Vitamin D und Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'rachitis_karies_prophylaxe',
        ),
        FormItem('u6.advice.topics.addiction', 'Sucht', kind: ItemKind.adviceTopic),
        FormItem(
          'u6.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
        FormItem(
          'u6.advice.topics.oral_hygiene',
          'Hinweise zur Mundhygiene (Zahnpflege) und zahnschonende Ernährung',
          kind: ItemKind.adviceTopic,
        ),
        FormItem(
          'u6.advice.topics.regional_support',
          'Informationen zu regionalen Unterstützungsangeboten',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Eltern-Kind-Hilfen, Frühe Hilfen)',
          glossaryKey: 'fruehe_hilfen',
        ),
        FormItem(
          'u6.advice.topics.dentist_referral',
          'Verweis zur Zahnärztin oder zum Zahnarzt zur zahnärztlichen Früherkennungsuntersuchung',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'zahnaerztliche_frueherkennung',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u6.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u7 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u7.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle, schwere ungewöhnliche und häufige Infektionen',
          kind: ItemKind.flag,
        ),
        FormItem('u7.anam.current.eating', 'Essverhalten nicht altersgemäß', kind: ItemKind.flag),
        FormItem('u7.anam.current.abnormal_stools', 'abnorme Stühle', kind: ItemKind.flag),
        FormItem(
          'u7.anam.current.fluoride',
          'Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.flag,
          glossaryKey: 'kariesprophylaxe',
        ),
        FormItem(
          'u7.anam.current.hearing',
          'Hörvermögen',
          kind: ItemKind.flag,
          hint: 'Reaktion auf leise/laute Schallreize, Kopf- bzw. Blickwendung zur Schallquelle',
        ),
        FormItem('u7.anam.current.snoring', 'regelmäßiges Schnarchen', kind: ItemKind.flag),
        FormItem(
          'u7.anam.current.speech_satisfied',
          'Sind Sie mit der Sprachentwicklung Ihres Kindes zufrieden?',
          kind: ItemKind.flag,
        ),
        FormItem('u7.anam.current.understood', 'Wird Ihr Kind von der Umgebung gut verstanden?', kind: ItemKind.flag),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u7.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u7.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u7.dev.gross_motor.milestone',
          'Kann über längere Zeit frei und sicher gehen. Geht 3 Stufen im Kinderschritt hinunter, hält sich mit einer Hand fest.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u7.dev.fine_motor.milestone',
          'Malt flache Spirale. Kann eingewickelte Bonbons oder andere kleine Gegenstände auswickeln oder auspacken.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u7.dev.perception.milestone',
          'Stapelt 3 Würfel. Zeigt im Bilderbuch auf bekannte Gegenstände.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('language', 'Sprache', [
        FormItem(
          'u7.dev.language.milestone',
          'Einwortsprache (wenigstens 10 richtige Wörter ohne Mama und Papa). Versteht und befolgt einfache Aufforderungen. Drückt durch Gestik oder Sprache (Kopfschütteln oder Nein-Sagen) aus, dass es etwas ablehnt oder eigene Vorstellungen hat. Zeigt oder blickt auf 3 benannte Körperteile.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u7.dev.social.milestone',
          'Bleibt und spielt etwa 15 min alleine, auch wenn die Mutter/der Vater nicht im Zimmer, jedoch in der Nähe ist. Kann mit dem Löffel selber essen. Hat Interesse an anderen Kindern.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('interaction', 'Interaktion/Kommunikation', [
        FormItem(
          'u7.dev.interaction.milestone',
          'Versucht Eltern irgendwo hinzuziehen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u7.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem(
          'u7.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u7.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u7.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u7.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u7.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem('u7.exam.chest.retractions', 'Einziehungen', kind: ItemKind.abnormality, glossaryKey: 'einziehungen'),
        FormItem(
          'u7.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u7.exam.chest.nipple_distance',
          'Mamillenabstand',
          kind: ItemKind.abnormality,
          glossaryKey: 'mamillenabstand',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem(
          'u7.exam.abdomen.undescended_testis',
          'Hodenhochstand rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'hodenhochstand',
        ),
        FormItem(
          'u7.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u7.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u7.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u7.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u7.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u7.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u7.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u7.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u7.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem(
          'u7.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem('u7.exam.mouth.teeth_mucosa', 'Auffälligkeiten an Zähnen und Schleimhaut', kind: ItemKind.abnormality),
        FormItem('u7.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem('u7.exam.mouth.salivation', 'Speichelfluss', kind: ItemKind.abnormality),
        FormItem('u7.exam.mouth.voice', 'auffälliger Stimmklang', kind: ItemKind.abnormality),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u7.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u7.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u7.exam.eyes.head_tilt',
          'Kopffehlhaltung',
          kind: ItemKind.abnormality,
          glossaryKey: 'kopffehlhaltung',
        ),
        FormItem(
          'u7.exam.eyes.brueckner',
          'Brückner-Test: Transilluminationsunterschied',
          kind: ItemKind.abnormality,
          hint: '(z. B. bei Trübung der brechenden Medien, Strabismus, Anisometropie)',
          glossaryKey: 'brueckner_test',
        ),
        FormItem(
          'u7.exam.eyes.pupils',
          'Pupillenstatus: Vergleich Größe, Form, Lichtreaktion rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'pupillenstatus',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u7.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u7.advice.topics.dental_care', 'Hinweis zur Zahnpflege (Fluorid)', kind: ItemKind.adviceTopic),
        FormItem('u7.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u7.advice.topics.language',
          'Sprachberatung: Förderung von „Muttersprache“ und deutscher Sprache',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem('u7.advice.topics.exercise', 'Bewegung', kind: ItemKind.adviceTopic),
        FormItem('u7.advice.topics.nutrition', 'Ernährung', kind: ItemKind.adviceTopic),
        FormItem(
          'u7.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
        FormItem(
          'u7.advice.topics.dentist_referral',
          'Verweis zur Zahnärztin oder zum Zahnarzt zur zahnärztlichen Früherkennungsuntersuchung',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'zahnaerztliche_frueherkennung',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u7.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u7a = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u7a.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle, schwere ungewöhnliche und häufige Infektionen',
          kind: ItemKind.flag,
        ),
        FormItem('u7a.anam.current.eating', 'Essverhalten nicht altersgemäß', kind: ItemKind.flag),
        FormItem('u7a.anam.current.abnormal_stools', 'abnorme Stühle', kind: ItemKind.flag),
        FormItem(
          'u7a.anam.current.fluoride',
          'Kariesprophylaxe mittels Fluorid',
          kind: ItemKind.flag,
          glossaryKey: 'kariesprophylaxe',
        ),
        FormItem('u7a.anam.current.hearing', 'Hörvermögen', kind: ItemKind.flag),
        FormItem('u7a.anam.current.snoring', 'regelmäßiges Schnarchen', kind: ItemKind.flag),
        FormItem(
          'u7a.anam.current.speech_satisfied',
          'Sind Sie mit der Sprachentwicklung Ihres Kindes zufrieden?',
          kind: ItemKind.flag,
        ),
        FormItem('u7a.anam.current.understood', 'Wird Ihr Kind von der Umgebung gut verstanden?', kind: ItemKind.flag),
        FormItem('u7a.anam.current.stutter', 'Stottert Ihr Kind?', kind: ItemKind.flag),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u7a.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u7a.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u7a.dev.gross_motor.milestone',
          'Beidseitiges Abhüpfen von der untersten Treppenstufe mit sicherer Gleichgewichtskontrolle. Steigt 2 Stufen im Erwachsenenschritt, hält sich mit der Hand fest.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u7a.dev.fine_motor.milestone',
          'Präziser Dreifinger-Spitzgriff (Daumen, Zeige-Mittelfinger) zur Manipulation auch sehr kleiner Gegenstände möglich.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u7a.dev.perception.milestone',
          'Kann zuhören und konzentriert spielen, Als-Ob-Spiele. Öffnet große Knöpfe selbst.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('language', 'Sprache', [
        FormItem(
          'u7a.dev.language.milestone',
          'Spricht mindestens Dreiwortsätze. Spricht von sich in der Ich-Form. Kennt und sagt seinen Rufnamen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u7a.dev.social.milestone',
          'Kann sich gut über einige Stunden trennen, wenn es von vertrauter Person betreut wird. Beteiligt sich an häuslichen Tätigkeiten, will mithelfen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('interaction', 'Interaktion/Kommunikation', [
        FormItem(
          'u7a.dev.interaction.milestone',
          'Gemeinsames Spielen mit gleichaltrigen Kindern, auch Rollenspiele.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u7a.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem(
          'u7a.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u7a.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem(
          'u7a.exam.chest.auscultation',
          'Auskultation',
          kind: ItemKind.abnormality,
          glossaryKey: 'auskultation',
        ),
        FormItem('u7a.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u7a.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem(
          'u7a.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u7a.exam.chest.nipple_distance',
          'Mamillenabstand',
          kind: ItemKind.abnormality,
          glossaryKey: 'mamillenabstand',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem(
          'u7a.exam.abdomen.undescended_testis',
          'Hodenhochstand rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'hodenhochstand',
        ),
        FormItem(
          'u7a.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u7a.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u7a.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u7a.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u7a.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u7a.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u7a.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u7a.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u7a.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem('u7a.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u7a.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem(
          'u7a.exam.mouth.teeth_mucosa',
          'Auffälligkeiten an Zähnen und Schleimhaut',
          kind: ItemKind.abnormality,
        ),
        FormItem(
          'u7a.exam.mouth.jaw_anomaly',
          'Kieferanomalie',
          kind: ItemKind.abnormality,
          glossaryKey: 'kieferanomalie',
        ),
        FormItem('u7a.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
        FormItem(
          'u7a.exam.mouth.mouth_open',
          'fehlender Mundschluss',
          kind: ItemKind.abnormality,
          glossaryKey: 'mundschluss',
        ),
        FormItem('u7a.exam.mouth.nasal_obstruction', 'behinderte Nasenatmung', kind: ItemKind.abnormality),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u7a.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u7a.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u7a.exam.eyes.head_tilt',
          'Kopffehlhaltung',
          kind: ItemKind.abnormality,
          glossaryKey: 'kopffehlhaltung',
        ),
        FormItem(
          'u7a.exam.eyes.pupils',
          'Pupillenstatus auffällig',
          kind: ItemKind.abnormality,
          hint: '(Größe, Form, Lichtreaktion rechts/links)',
          glossaryKey: 'pupillenstatus',
        ),
        FormItem(
          'u7a.exam.eyes.corneal_reflex',
          'Hornhautreflexbildchen auffällig',
          kind: ItemKind.abnormality,
          hint: '(Strabismus)',
          glossaryKey: 'hornhautreflexbildchen',
        ),
        FormItem(
          'u7a.exam.eyes.stereo',
          'Stereo-Test auffällig',
          kind: ItemKind.abnormality,
          hint: '(z. B. Lang-Test, Titmus-Test, TNO-Test)',
          glossaryKey: 'stereo_test',
        ),
        FormItem(
          'u7a.exam.eyes.vision_right',
          'Sehschwäche rechts',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
        FormItem(
          'u7a.exam.eyes.vision_left',
          'Sehschwäche links',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
        FormItem(
          'u7a.exam.eyes.vision_diff',
          'Rechts-Links-Differenz',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u7a.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u7a.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u7a.advice.topics.language',
          'Sprachberatung: Förderung von „Muttersprache“ und deutscher Sprache',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem('u7a.advice.topics.nutrition', 'Ernährung', kind: ItemKind.adviceTopic),
        FormItem('u7a.advice.topics.exercise', 'Bewegung', kind: ItemKind.adviceTopic),
        FormItem(
          'u7a.advice.topics.media',
          'Medien',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Medienkonsum, TV, Spielekonsolen, Dauerbeschallung)',
        ),
        FormItem(
          'u7a.advice.topics.dental_info',
          'Information über zahnärztliche Vorsorge ab 30 Monaten',
          kind: ItemKind.adviceTopic,
        ),
        FormItem(
          'u7a.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
        FormItem(
          'u7a.advice.topics.dentist_referral',
          'Verweis zur Zahnärztin oder zum Zahnarzt zur zahnärztlichen Früherkennungsuntersuchung',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'zahnaerztliche_frueherkennung',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u7a.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u8 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u8.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle, schwere ungewöhnliche und häufige Infektionen',
          kind: ItemKind.flag,
        ),
        FormItem('u8.anam.current.snoring', 'regelmäßiges Schnarchen', kind: ItemKind.flag),
        FormItem(
          'u8.anam.current.speech_satisfied',
          'Sind Sie mit der Sprachentwicklung Ihres Kindes zufrieden?',
          kind: ItemKind.flag,
        ),
        FormItem('u8.anam.current.understood', 'Wird Ihr Kind von der Umgebung gut verstanden?', kind: ItemKind.flag),
        FormItem('u8.anam.current.stutter', 'Stottert Ihr Kind?', kind: ItemKind.flag),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u8.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u8.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u8.dev.gross_motor.milestone',
          'Laufrad oder ähnliches Fahrzeug wird zielgerichtet und sicher bewegt. Hüpft über ein 20-50 cm breites Blatt.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u8.dev.fine_motor.milestone',
          'Mal-Zeichenstift wird richtig zwischen den ersten drei Fingern gehalten. Zeichnet geschlossene Kreise.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem('u8.dev.perception.milestone', 'Fragt warum, wie, wo, wieso, woher.', kind: ItemKind.milestoneNotMet),
      ]),
      FormGroup('language', 'Sprache', [
        FormItem(
          'u8.dev.language.milestone',
          'Spricht 6-Wortsätze in Kindersprache. Geschichten werden etwa in zeitlichem und logischem Verlauf wiedergegeben.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u8.dev.social.milestone',
          'Kann sich selbst an- und ausziehen. Gießt Flüssigkeiten ein. Bei alltäglichen Ereignissen kann das Kind seine Emotionen meist selbst regulieren. Toleriert meist leichtere, übliche Enttäuschungen, Freude, Ängste, Stress-Situationen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('interaction', 'Interaktion/Kommunikation', [
        FormItem(
          'u8.dev.interaction.milestone',
          'Gemeinsames Spielen mit gleichaltrigen Kindern, auch Rollenspiele, hält sich an Spielregeln.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u8.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem(
          'u8.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u8.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u8.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u8.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u8.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem(
          'u8.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u8.exam.chest.nipple_distance',
          'Mamillenabstand',
          kind: ItemKind.abnormality,
          glossaryKey: 'mamillenabstand',
        ),
        FormItem('u8.exam.chest.rickets', 'Hinweis auf Rachitis', kind: ItemKind.abnormality, glossaryKey: 'rachitis'),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem(
          'u8.exam.abdomen.undescended_testis',
          'Hodenhochstand rechts/links',
          kind: ItemKind.abnormality,
          glossaryKey: 'hodenhochstand',
        ),
        FormItem(
          'u8.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u8.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
        FormItem(
          'u8.exam.abdomen.urine',
          'auffälliger Harnbefund',
          kind: ItemKind.abnormality,
          hint: '(Mehrfachteststreifen)',
          glossaryKey: 'mehrfachteststreifen',
        ),
      ]),
      FormGroup('ears', 'Ohren', [
        FormItem(
          'u8.exam.ears.hearing_right',
          'Hörtest rechts',
          kind: ItemKind.abnormality,
          hint: 'Hörtest mittels Screeningaudiometrie (Bestimmung der Hörschwelle in Luftleitung mit mindestens 5 Prüffrequenzen)',
          glossaryKey: 'screeningaudiometrie',
        ),
        FormItem(
          'u8.exam.ears.hearing_left',
          'Hörtest links',
          kind: ItemKind.abnormality,
          hint: 'Hörtest mittels Screeningaudiometrie (Bestimmung der Hörschwelle in Luftleitung mit mindestens 5 Prüffrequenzen)',
          glossaryKey: 'screeningaudiometrie',
        ),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u8.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u8.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u8.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u8.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem(
          'u8.exam.musculo.forward_bend',
          'Vorbeugetest',
          kind: ItemKind.abnormality,
          glossaryKey: 'vorbeugetest',
        ),
        FormItem('u8.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u8.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u8.exam.musculo.spontaneous_motor',
          'Spontanmotorik',
          kind: ItemKind.abnormality,
          glossaryKey: 'spontanmotorik',
        ),
        FormItem(
          'u8.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem('u8.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u8.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
        FormItem(
          'u8.exam.musculo.rickets_limbs',
          'Hinweis auf Rachitis an den Extremitäten',
          kind: ItemKind.abnormality,
          glossaryKey: 'rachitis',
        ),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem('u8.exam.mouth.teeth_mucosa', 'Auffälligkeiten an Zähnen und Schleimhaut', kind: ItemKind.abnormality),
        FormItem(
          'u8.exam.mouth.jaw_anomaly',
          'Kieferanomalie',
          kind: ItemKind.abnormality,
          glossaryKey: 'kieferanomalie',
        ),
        FormItem('u8.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u8.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u8.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u8.exam.eyes.head_tilt',
          'Kopffehlhaltung',
          kind: ItemKind.abnormality,
          glossaryKey: 'kopffehlhaltung',
        ),
        FormItem(
          'u8.exam.eyes.pupils',
          'Pupillenstatus auffällig',
          kind: ItemKind.abnormality,
          hint: '(Größe, Form, Lichtreaktion rechts/links)',
          glossaryKey: 'pupillenstatus',
        ),
        FormItem(
          'u8.exam.eyes.corneal_reflex',
          'Hornhautreflexbildchen auffällig',
          kind: ItemKind.abnormality,
          hint: '(Strabismus)',
          glossaryKey: 'hornhautreflexbildchen',
        ),
        FormItem(
          'u8.exam.eyes.stereo',
          'Stereo-Test auffällig',
          kind: ItemKind.abnormality,
          hint: '(z. B. Lang-Test, Titmus-Test, TNO-Test)',
          glossaryKey: 'stereo_test',
        ),
        FormItem(
          'u8.exam.eyes.vision_right',
          'Sehschwäche rechts',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, E-Haken, Landoltringe mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
        FormItem(
          'u8.exam.eyes.vision_left',
          'Sehschwäche links',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, E-Haken, Landoltringe mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
        FormItem(
          'u8.exam.eyes.vision_diff',
          'Rechts-Links-Differenz',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, E-Haken, Landoltringe mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u8.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem('u8.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u8.advice.topics.language',
          'Sprachberatung: Förderung von deutscher Sprache und „Muttersprache“',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem(
          'u8.advice.topics.media',
          'Medien',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Medienkonsum, TV, Spielekonsolen, Dauerbeschallung)',
        ),
        FormItem('u8.advice.topics.nutrition', 'Ernährung', kind: ItemKind.adviceTopic),
        FormItem('u8.advice.topics.exercise', 'Bewegung', kind: ItemKind.adviceTopic),
        FormItem(
          'u8.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
        FormItem(
          'u8.advice.topics.dentist_referral',
          'Verweis zur Zahnärztin oder zum Zahnarzt zur zahnärztlichen Früherkennungsuntersuchung',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'zahnaerztliche_frueherkennung',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u8.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _u9 = [
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('current', 'Aktuelle Anamnese des Kindes', [
        FormItem(
          'u9.anam.current.serious_illness',
          'schwerwiegende Erkrankungen seit der letzten Untersuchung, Operationen, Krampfanfälle, schwere ungewöhnliche und häufige Infektionen',
          kind: ItemKind.flag,
        ),
        FormItem('u9.anam.current.hearing', 'Hörvermögen', kind: ItemKind.flag),
        FormItem(
          'u9.anam.current.speech_satisfied',
          'Sind Sie mit der Sprachentwicklung Ihres Kindes zufrieden?',
          kind: ItemKind.flag,
        ),
        FormItem('u9.anam.current.understood', 'Wird Ihr Kind von der Umgebung gut verstanden?', kind: ItemKind.flag),
        FormItem('u9.anam.current.stutter', 'Stottert Ihr Kind?', kind: ItemKind.flag),
      ]),
      FormGroup('social', 'Sozialanamnese', [
        FormItem('u9.anam.social.care', 'Betreuungssituation', kind: ItemKind.flag),
        FormItem('u9.anam.social.family_stress', 'besondere Belastungen in der Familie', kind: ItemKind.flag),
      ]),
    ],
  ),
  FormSection(
    id: 'dev',
    title: 'Orientierende Beurteilung der Entwicklung',
    kind: SectionKind.development,
    instruction: 'Nur ankreuzen, wenn die Items NICHT erfüllt werden!',
    groups: [
      FormGroup('gross_motor', 'Grobmotorik', [
        FormItem(
          'u9.dev.gross_motor.milestone',
          'Hüpft auf einem Bein, jeweils rechts und links, und kurzer Einbeinstand. Größere Bälle können aufgefangen werden. Läuft Treppen vorwärts rauf und runter im Erwachsenenschritt (wechselfüßig) ohne sich festzuhalten.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('fine_motor', 'Feinmotorik', [
        FormItem(
          'u9.dev.fine_motor.milestone',
          'Nachmalen eines Kreises, Quadrates, Dreiecks möglich. Stifthaltung wie ein Erwachsener. Kann mit einer Kinderschere an einer geraden Linie entlang schneiden.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('perception', 'Perzeption/Kognition', [
        FormItem(
          'u9.dev.perception.milestone',
          'Mindestens 3 Farben werden erkannt und richtig benannt.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('language', 'Sprache', [
        FormItem(
          'u9.dev.language.milestone',
          'Fehlerfreie Aussprache, vereinzelt können noch Laute fehlerhaft ausgesprochen werden. Ereignisse und Geschichten werden im richtigen zeitlichen und logischen Ablauf wiedergegeben in korrekten, jedoch noch einfach strukturierten Sätzen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('social', 'Soziale/emotionale Kompetenz', [
        FormItem(
          'u9.dev.social.milestone',
          'Kann sich mit anderen Kindern gut im Spiel abwechseln. Ist bereit zu teilen. Kind kann seine Emotionen meist selbst regulieren. Toleriert meist leichtere, übliche Enttäuschungen.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
      FormGroup('interaction', 'Interaktion/Kommunikation', [
        FormItem(
          'u9.dev.interaction.milestone',
          'Das Kind lädt andere Kinder zu sich ein und wird selbst eingeladen. Intensive Rollenspiele: Verkleiden, Verwandlung in Tiere, Vorbilder (Ritter, Piraten, Helden), auch mit anderen Kindern.',
          kind: ItemKind.milestoneNotMet,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'exam',
    title: 'Untersuchung',
    kind: SectionKind.examination,
    instruction: 'Nur Auffälligkeiten ankreuzen!',
    groups: [
      FormGroup('skin', 'Haut', [
        FormItem('u9.exam.skin.pallor', 'auffällige Blässe', kind: ItemKind.abnormality),
        FormItem(
          'u9.exam.skin.injury_signs',
          'Anhalt für Verletzungen',
          kind: ItemKind.abnormality,
          hint: '(z. B. Hämatome, Petechien, Verbrennungen, Narben)',
          glossaryKey: 'petechien',
        ),
        FormItem('u9.exam.skin.inflammatory', 'entzündliche Hautveränderungen', kind: ItemKind.abnormality),
      ]),
      FormGroup('chest', 'Thorax, Lunge, Atemwege', [
        FormItem('u9.exam.chest.auscultation', 'Auskultation', kind: ItemKind.abnormality, glossaryKey: 'auskultation'),
        FormItem('u9.exam.chest.breath_sounds', 'Atemgeräusch', kind: ItemKind.abnormality),
        FormItem('u9.exam.chest.resp_rate', 'Atemfrequenz', kind: ItemKind.abnormality),
        FormItem(
          'u9.exam.chest.thorax_shape',
          'Thoraxkonfiguration',
          kind: ItemKind.abnormality,
          glossaryKey: 'thoraxkonfiguration',
        ),
        FormItem(
          'u9.exam.chest.nipple_distance',
          'Mamillenabstand',
          kind: ItemKind.abnormality,
          glossaryKey: 'mamillenabstand',
        ),
      ]),
      FormGroup('abdomen', 'Abdomen, Genitale (inkl. Analregion)', [
        FormItem(
          'u9.exam.abdomen.liver_spleen',
          'Leber- und Milzgröße',
          kind: ItemKind.abnormality,
          glossaryKey: 'leber_milz',
        ),
        FormItem('u9.exam.abdomen.hernia', 'Hernien', kind: ItemKind.abnormality, glossaryKey: 'hernie'),
      ]),
      FormGroup('heart', 'Herz, Kreislauf', [
        FormItem('u9.exam.heart.heart_rate', 'Herzfrequenz', kind: ItemKind.abnormality),
        FormItem('u9.exam.heart.heart_rhythm', 'Herzrhythmus', kind: ItemKind.abnormality),
        FormItem('u9.exam.heart.heart_sounds', 'Herztöne', kind: ItemKind.abnormality),
        FormItem(
          'u9.exam.heart.murmur',
          'Herznebengeräusche',
          kind: ItemKind.abnormality,
          glossaryKey: 'herznebengeraeusche',
        ),
      ]),
      FormGroup('musculo', 'Bewegungsapparat (Knochen, Muskeln, Nerven)', [
        FormItem('u9.exam.musculo.asymmetry', 'Asymmetrien', kind: ItemKind.abnormality),
        FormItem('u9.exam.musculo.tilt', 'Schiefhaltung', kind: ItemKind.abnormality),
        FormItem(
          'u9.exam.musculo.passive_mobility',
          'passive Beweglichkeit der großen Gelenke',
          kind: ItemKind.abnormality,
        ),
        FormItem('u9.exam.musculo.muscle_tone', 'Muskeltonus', kind: ItemKind.abnormality, glossaryKey: 'muskeltonus'),
        FormItem(
          'u9.exam.musculo.tendon_reflexes',
          'Muskeleigenreflexe',
          kind: ItemKind.abnormality,
          glossaryKey: 'muskeleigenreflexe',
        ),
      ]),
      FormGroup('mouth', 'Mundhöhle, Kiefer, Nase', [
        FormItem('u9.exam.mouth.teeth_mucosa', 'Auffälligkeiten an Zähnen und Schleimhaut', kind: ItemKind.abnormality),
        FormItem(
          'u9.exam.mouth.jaw_anomaly',
          'Kieferanomalie',
          kind: ItemKind.abnormality,
          glossaryKey: 'kieferanomalie',
        ),
        FormItem('u9.exam.mouth.injury_signs', 'Verletzungszeichen', kind: ItemKind.abnormality),
      ]),
      FormGroup('eyes', 'Augen', [
        FormItem(
          'u9.exam.eyes.morphology',
          'morphologische Auffälligkeiten',
          kind: ItemKind.abnormality,
          glossaryKey: 'augen_morphologie',
        ),
        FormItem('u9.exam.eyes.nystagmus', 'Nystagmus', kind: ItemKind.abnormality, glossaryKey: 'nystagmus'),
        FormItem(
          'u9.exam.eyes.head_tilt',
          'Kopffehlhaltung',
          kind: ItemKind.abnormality,
          glossaryKey: 'kopffehlhaltung',
        ),
        FormItem(
          'u9.exam.eyes.pupils',
          'Pupillenstatus auffällig',
          kind: ItemKind.abnormality,
          hint: '(Größe, Form, Lichtreaktion rechts/links)',
          glossaryKey: 'pupillenstatus',
        ),
        FormItem(
          'u9.exam.eyes.corneal_reflex',
          'Hornhautreflexbildchen auffällig',
          kind: ItemKind.abnormality,
          hint: '(Strabismus)',
          glossaryKey: 'hornhautreflexbildchen',
        ),
        FormItem(
          'u9.exam.eyes.stereo',
          'Stereo-Test auffällig',
          kind: ItemKind.abnormality,
          hint: '(z. B. Lang-Test, Titmus-Test, TNO-Test)',
          glossaryKey: 'stereo_test',
        ),
        FormItem(
          'u9.exam.eyes.vision_right',
          'Sehschwäche rechts',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, E-Haken, Landoltringe mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
        FormItem(
          'u9.exam.eyes.vision_left',
          'Sehschwäche links',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, E-Haken, Landoltringe mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
        FormItem(
          'u9.exam.eyes.vision_diff',
          'Rechts-Links-Differenz',
          kind: ItemKind.abnormality,
          hint: 'Sehtest (monokulare Prüfung, z. B. mit Okklusionspflaster): nonverbale Formenwiedererkennungstests, z. B. Lea-Hyvärinen-Test, Sheridan-Gardiner-Test, H-Test nach Hohmann/Haase, E-Haken, Landoltringe mittels Einzeloptotypen in 3 m Abstand',
          glossaryKey: 'sehtest',
        ),
      ]),
      FormGroup('parents', '', [
        FormItem(
          'u9.exam.parents.dissatisfied',
          'Eltern sind unzufrieden mit der Entwicklung und dem Verhalten des Kindes, weil:',
          kind: ItemKind.text,
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    instruction: 'Bei erweitertem Beratungsbedarf bitte ankreuzen!',
    groups: [
      FormGroup('topics', 'Beratung vor allem zu folgenden Themen', [
        FormItem(
          'u9.advice.topics.fluoride',
          'Kariesprophylaxe mittels Fluorid prüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'kariesprophylaxe',
        ),
        FormItem('u9.advice.topics.accidents', 'Unfallverhütung', kind: ItemKind.adviceTopic),
        FormItem(
          'u9.advice.topics.language',
          'Sprachberatung: Förderung von deutscher Sprache und „Muttersprache“',
          kind: ItemKind.adviceTopic,
          hint: '(einschließlich der Laut- und Gebärdensprache)',
        ),
        FormItem(
          'u9.advice.topics.exercise',
          'Bewegung und Adipositasprävention',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'adipositaspraevention',
        ),
        FormItem('u9.advice.topics.nutrition', 'Ernährung', kind: ItemKind.adviceTopic),
        FormItem(
          'u9.advice.topics.media',
          'Medien',
          kind: ItemKind.adviceTopic,
          hint: '(z. B. Medienkonsum, TV, Spielekonsolen, Dauerbeschallung)',
        ),
        FormItem('u9.advice.topics.addiction', 'Sucht', kind: ItemKind.adviceTopic),
        FormItem(
          'u9.advice.topics.vaccination',
          'Aufklärung über Impfungen/Vorschlag eines Impftermins, Impfstatus entsprechend Schutzimpfungs-Richtlinie des G-BA überprüfen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'schutzimpfungs_richtlinie',
        ),
        FormItem(
          'u9.advice.topics.dentist_referral',
          'Verweis zur Zahnärztin oder zum Zahnarzt zur zahnärztlichen Früherkennungsuntersuchung',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'zahnaerztliche_frueherkennung',
        ),
      ]),
      FormGroup('remarks', '', [FormItem('u9.advice.remarks.remark', 'Bemerkung zur Beratung', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _z1 = [
  FormSection(
    id: 'find',
    title: 'Befunderhebung',
    kind: SectionKind.dentalFindings,
    instruction: 'Zutreffende Befunde bitte ankreuzen!',
    groups: [
      FormGroup('main', '', [
        FormItem('z1.find.plaque', 'Plaque', kind: ItemKind.flag, glossaryKey: 'plaque'),
        FormItem('z1.find.initial_lesion', 'kariöse Initialläsion', kind: ItemKind.flag, glossaryKey: 'initiallaesion'),
        FormItem('z1.find.carious_defect', 'kariöser Defekt', kind: ItemKind.flag, glossaryKey: 'karioeser_defekt'),
        FormItem('z1.find.front_trauma', 'Frontzahntrauma', kind: ItemKind.flag, glossaryKey: 'frontzahntrauma'),
        FormItem('z1.find.gingivitis', 'Zahnfleischbefund: Gingivitis', kind: ItemKind.flag, glossaryKey: 'gingivitis'),
      ]),
      FormGroup('more', '', [FormItem('z1.find.more', 'Weitere Befunde', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('eruption', '', [
        FormItem(
          'z1.anam.eruption.first_tooth_month',
          'Durchbruch des ersten Milchzahns',
          kind: ItemKind.number,
          unit: 'Lebensmonat',
        ),
      ]),
      FormGroup('nutrition', 'Ernährung', [
        FormItem('z1.anam.nutrition.breastfeeding', 'Stillen', kind: ItemKind.flag),
        FormItem(
          'z1.anam.nutrition.sweet_bottle',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z1.anam.nutrition.sweet_bottle_day',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken: tagsüber',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z1.anam.nutrition.sweet_bottle_night',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken: nachts',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z1.anam.nutrition.snacks_count',
          'Anzahl von Zwischenmahlzeiten mit zuckerhaltigen/säurehaltigen Getränken/Nahrungsmitteln',
          kind: ItemKind.number,
        ),
      ]),
      FormGroup('habits', 'Gewohnheiten', [
        FormItem('z1.anam.habits.thumb', 'Daumen-/Fingerlutschen', kind: ItemKind.flag),
        FormItem('z1.anam.habits.pacifier', 'Beruhigungssauger', kind: ItemKind.flag),
      ]),
      FormGroup('hygiene', 'Mundhygiene', [
        FormItem(
          'z1.anam.hygiene.brushing',
          'Zähnebürsten durch die Eltern weniger als 2 x täglich',
          kind: ItemKind.flag,
        ),
      ]),
      FormGroup('fluoride', 'Fluoridanwendung', [
        FormItem(
          'z1.anam.fluoride.tablets',
          'Fluoridtabletten',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridtabletten',
        ),
        FormItem(
          'z1.anam.fluoride.toothpaste',
          'Zahnpaste mit Fluorid',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
        ),
        FormItem(
          'z1.anam.fluoride.other_sources',
          'Andere Fluoridquellen',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridquellen',
        ),
      ]),
      FormGroup('notes', '', [FormItem('z1.anam.notes.notes', 'Besonderheiten', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    groups: [
      FormGroup('topics', '', [
        FormItem(
          'z1.advice.topics.etiology',
          'Aufklärung über die Ätiologie oraler Erkrankungen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'aetiologie',
        ),
        FormItem('z1.advice.topics.nutrition', 'Ernährungsberatung', kind: ItemKind.adviceTopic),
        FormItem('z1.advice.topics.hygiene', 'Mundhygieneberatung', kind: ItemKind.adviceTopic),
        FormItem(
          'z1.advice.topics.practical',
          'Praktische Anleitung der Betreuungspersonen zur Mundhygiene beim Baby',
          kind: ItemKind.adviceTopic,
        ),
      ]),
      FormGroup('toothpaste', 'Empfehlung zur Anwendung von Zahnpaste zu Hause', [
        FormItem(
          'z1.advice.toothpaste.paste_with_tablets',
          'Bei Fluoridgabe in Tablettenform: bis zum 12. Lebensmonat Zahnpaste ohne Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'fluoridtabletten',
        ),
        FormItem(
          'z1.advice.toothpaste.paste_without_tablets',
          'Ohne Fluoridgabe in Tablettenform: bis zum 24. Lebensmonat mit einer reiskorngroßen Menge Zahnpaste mit 1.000 ppm Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'ppm_fluorid',
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'measures',
    title: 'Maßnahmen in der Zahnarztpraxis',
    kind: SectionKind.other,
    groups: [
      FormGroup('main', '', [
        FormItem(
          'z1.measures.fluoride_varnish',
          'Fluoridlack appliziert',
          kind: ItemKind.flag,
          glossaryKey: 'fluoridlack',
        ),
        FormItem('z1.measures.treatment_needed', 'Behandlung notwendig', kind: ItemKind.flag),
      ]),
      FormGroup('remarks', '', [FormItem('z1.measures.remarks', 'Bemerkungen', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _z2 = [
  FormSection(
    id: 'find',
    title: 'Befunderhebung',
    kind: SectionKind.dentalFindings,
    instruction: 'Zutreffende Befunde bitte ankreuzen!',
    groups: [
      FormGroup('main', '', [
        FormItem('z2.find.plaque', 'Plaque', kind: ItemKind.flag, glossaryKey: 'plaque'),
        FormItem('z2.find.initial_lesion', 'kariöse Initialläsion', kind: ItemKind.flag, glossaryKey: 'initiallaesion'),
        FormItem('z2.find.carious_defect', 'kariöser Defekt', kind: ItemKind.flag, glossaryKey: 'karioeser_defekt'),
        FormItem('z2.find.destroyed_teeth', 'kariös zerstörte Zähne', kind: ItemKind.flag),
        FormItem('z2.find.mmh', 'Milchmolaren-Hypomineralisation', kind: ItemKind.flag, glossaryKey: 'mmh'),
        FormItem('z2.find.early_loss', 'vorzeitiger Zahnverlust', kind: ItemKind.flag),
        FormItem('z2.find.front_trauma', 'Frontzahntrauma', kind: ItemKind.flag, glossaryKey: 'frontzahntrauma'),
        FormItem('z2.find.gingivitis', 'Zahnfleischbefund: Gingivitis', kind: ItemKind.flag, glossaryKey: 'gingivitis'),
      ]),
      FormGroup('more', '', [FormItem('z2.find.more', 'Weitere Befunde', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('nutrition', 'Ernährung', [
        FormItem('z2.anam.nutrition.breastfeeding', 'Stillen', kind: ItemKind.flag),
        FormItem('z2.anam.nutrition.solid_food', 'Feste Nahrung', kind: ItemKind.flag),
        FormItem(
          'z2.anam.nutrition.sweet_bottle',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z2.anam.nutrition.sweet_bottle_day',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken: tagsüber',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z2.anam.nutrition.sweet_bottle_night',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken: nachts',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z2.anam.nutrition.snacks_count',
          'Anzahl von Zwischenmahlzeiten mit zuckerhaltigen/säurehaltigen Getränken/Nahrungsmitteln',
          kind: ItemKind.number,
        ),
      ]),
      FormGroup('habits', 'Gewohnheiten', [
        FormItem('z2.anam.habits.thumb', 'Daumen-/Fingerlutschen', kind: ItemKind.flag),
        FormItem('z2.anam.habits.pacifier', 'Beruhigungssauger', kind: ItemKind.flag),
      ]),
      FormGroup('hygiene', 'Mundhygiene', [
        FormItem(
          'z2.anam.hygiene.brushing',
          'Zähnebürsten durch die Eltern weniger als 2 x täglich',
          kind: ItemKind.flag,
        ),
      ]),
      FormGroup('fluoride', 'Fluoridanwendung', [
        FormItem(
          'z2.anam.fluoride.tablets',
          'Fluoridtabletten',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridtabletten',
        ),
        FormItem(
          'z2.anam.fluoride.toothpaste',
          'Zahnpaste mit Fluorid',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
        ),
        FormItem(
          'z2.anam.fluoride.other_sources',
          'Andere Fluoridquellen',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridquellen',
        ),
      ]),
      FormGroup('notes', '', [FormItem('z2.anam.notes.notes', 'Besonderheiten', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    groups: [
      FormGroup('topics', '', [
        FormItem(
          'z2.advice.topics.etiology',
          'Aufklärung über die Ätiologie oraler Erkrankungen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'aetiologie',
        ),
        FormItem('z2.advice.topics.nutrition', 'Ernährungsberatung', kind: ItemKind.adviceTopic),
        FormItem('z2.advice.topics.hygiene', 'Mundhygieneberatung', kind: ItemKind.adviceTopic),
        FormItem(
          'z2.advice.topics.practical',
          'Praktische Anleitung der Betreuungspersonen zur Mundhygiene beim Kind',
          kind: ItemKind.adviceTopic,
        ),
      ]),
      FormGroup('toothpaste', 'Empfehlung zur Anwendung von Zahnpaste zu Hause', [
        FormItem(
          'z2.advice.toothpaste.paste_with_tablets',
          'Bei Fluoridgabe in Tablettenform: bis zum 12. Lebensmonat Zahnpaste ohne Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'fluoridtabletten',
        ),
        FormItem(
          'z2.advice.toothpaste.paste_without_tablets',
          'Ohne Fluoridgabe in Tablettenform: bis zum 24. Lebensmonat mit einer reiskorngroßen Menge Zahnpaste mit 1.000 ppm Fluorid',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'ppm_fluorid',
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'measures',
    title: 'Maßnahmen in der Zahnarztpraxis',
    kind: SectionKind.other,
    groups: [
      FormGroup('main', '', [
        FormItem(
          'z2.measures.fluoride_varnish',
          'Fluoridlack appliziert',
          kind: ItemKind.flag,
          glossaryKey: 'fluoridlack',
        ),
        FormItem('z2.measures.treatment_needed', 'Behandlung notwendig', kind: ItemKind.flag),
      ]),
      FormGroup('remarks', '', [FormItem('z2.measures.remarks', 'Bemerkungen', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _z3 = [
  FormSection(
    id: 'find',
    title: 'Befunderhebung',
    kind: SectionKind.dentalFindings,
    instruction: 'Zutreffende Befunde bitte ankreuzen!',
    groups: [
      FormGroup('main', '', [
        FormItem('z3.find.plaque', 'Plaque', kind: ItemKind.flag, glossaryKey: 'plaque'),
        FormItem('z3.find.initial_lesion', 'kariöse Initialläsion', kind: ItemKind.flag, glossaryKey: 'initiallaesion'),
        FormItem('z3.find.carious_defect', 'kariöser Defekt', kind: ItemKind.flag, glossaryKey: 'karioeser_defekt'),
        FormItem('z3.find.destroyed_teeth', 'kariös zerstörte Zähne', kind: ItemKind.flag),
        FormItem('z3.find.mmh', 'Milchmolaren-Hypomineralisation', kind: ItemKind.flag, glossaryKey: 'mmh'),
        FormItem('z3.find.early_loss', 'vorzeitiger Zahnverlust', kind: ItemKind.flag),
        FormItem('z3.find.front_trauma', 'Frontzahntrauma', kind: ItemKind.flag, glossaryKey: 'frontzahntrauma'),
        FormItem('z3.find.gingivitis', 'Zahnfleischbefund: Gingivitis', kind: ItemKind.flag, glossaryKey: 'gingivitis'),
      ]),
      FormGroup('more', '', [FormItem('z3.find.more', 'Weitere Befunde', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('nutrition', 'Ernährung', [
        FormItem('z3.anam.nutrition.breastfeeding', 'Stillen', kind: ItemKind.flag),
        FormItem('z3.anam.nutrition.solid_food', 'Feste Nahrung', kind: ItemKind.flag),
        FormItem(
          'z3.anam.nutrition.sweet_bottle',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z3.anam.nutrition.sweet_bottle_day',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken: tagsüber',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z3.anam.nutrition.sweet_bottle_night',
          'Nuckelflasche/Trinklernbecher mit gesüßten Getränken: nachts',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z3.anam.nutrition.snacks_count',
          'Anzahl von Zwischenmahlzeiten mit zuckerhaltigen/säurehaltigen Getränken/Nahrungsmitteln',
          kind: ItemKind.number,
        ),
      ]),
      FormGroup('habits', 'Gewohnheiten', [
        FormItem('z3.anam.habits.thumb', 'Daumen-/Fingerlutschen', kind: ItemKind.flag),
        FormItem('z3.anam.habits.pacifier', 'Beruhigungssauger', kind: ItemKind.flag),
        FormItem(
          'z3.anam.habits.infantile_swallow',
          'infantiles Schlucken',
          kind: ItemKind.flag,
          glossaryKey: 'infantiles_schlucken',
        ),
        FormItem('z3.anam.habits.speech_disorder', 'Sprechstörung', kind: ItemKind.flag),
      ]),
      FormGroup('hygiene', 'Mundhygiene', [
        FormItem(
          'z3.anam.hygiene.brushing',
          'Zähnebürsten durch die Eltern weniger als 2 x täglich',
          kind: ItemKind.flag,
        ),
      ]),
      FormGroup('fluoride', 'Fluoridanwendung', [
        FormItem(
          'z3.anam.fluoride.tablets',
          'Fluoridtabletten',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridtabletten',
        ),
        FormItem(
          'z3.anam.fluoride.toothpaste',
          'Zahnpaste mit Fluorid',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
        ),
        FormItem(
          'z3.anam.fluoride.other_sources',
          'Andere Fluoridquellen',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridquellen',
        ),
      ]),
      FormGroup('notes', '', [FormItem('z3.anam.notes.notes', 'Besonderheiten', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    groups: [
      FormGroup('topics', '', [
        FormItem(
          'z3.advice.topics.etiology',
          'Aufklärung über die Ätiologie oraler Erkrankungen',
          kind: ItemKind.adviceTopic,
          glossaryKey: 'aetiologie',
        ),
        FormItem('z3.advice.topics.nutrition', 'Ernährungsberatung', kind: ItemKind.adviceTopic),
        FormItem('z3.advice.topics.hygiene', 'Mundhygieneberatung', kind: ItemKind.adviceTopic),
        FormItem(
          'z3.advice.topics.practical',
          'Praktische Anleitung der Betreuungspersonen zur Mundhygiene beim Kind',
          kind: ItemKind.adviceTopic,
        ),
      ]),
      FormGroup('toothpaste', 'Empfehlung zur Anwendung von Zahnpaste zu Hause', [
        FormItem(
          'z3.advice.toothpaste.paste_rice',
          'bis zum 24. Lebensmonat: so groß wie ein Reiskorn',
          kind: ItemKind.adviceTopic,
          hint: 'Die Menge Zahnpaste mit 1.000 ppm Fluorid auf der Zahnbürste',
          glossaryKey: 'ppm_fluorid',
        ),
        FormItem(
          'z3.advice.toothpaste.paste_pea',
          'ab dem 24. Lebensmonat: so groß wie eine Erbse',
          kind: ItemKind.adviceTopic,
          hint: 'Die Menge Zahnpaste mit 1.000 ppm Fluorid auf der Zahnbürste',
          glossaryKey: 'ppm_fluorid',
        ),
      ]),
    ],
  ),
  FormSection(
    id: 'measures',
    title: 'Maßnahmen in der Zahnarztpraxis',
    kind: SectionKind.other,
    groups: [
      FormGroup('main', '', [
        FormItem(
          'z3.measures.fluoride_varnish',
          'Fluoridlack appliziert',
          kind: ItemKind.flag,
          glossaryKey: 'fluoridlack',
        ),
        FormItem('z3.measures.treatment_needed', 'Behandlung notwendig', kind: ItemKind.flag),
      ]),
      FormGroup('remarks', '', [FormItem('z3.measures.remarks', 'Bemerkungen', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _z4 = [
  FormSection(
    id: 'find',
    title: 'Befunderhebung',
    kind: SectionKind.dentalFindings,
    instruction: 'Zutreffende Befunde bitte ankreuzen!',
    groups: [
      FormGroup('main', '', [
        FormItem('z4.find.plaque', 'Plaque', kind: ItemKind.flag, glossaryKey: 'plaque'),
        FormItem('z4.find.initial_lesion', 'kariöse Initialläsion', kind: ItemKind.flag, glossaryKey: 'initiallaesion'),
        FormItem('z4.find.carious_defect', 'kariöser Defekt', kind: ItemKind.flag, glossaryKey: 'karioeser_defekt'),
        FormItem('z4.find.destroyed_teeth', 'kariös zerstörte Zähne', kind: ItemKind.flag),
        FormItem('z4.find.mmh', 'Milchmolaren-Hypomineralisation', kind: ItemKind.flag, glossaryKey: 'mmh'),
        FormItem('z4.find.early_loss', 'vorzeitiger Zahnverlust', kind: ItemKind.flag),
        FormItem('z4.find.front_trauma', 'Frontzahntrauma', kind: ItemKind.flag, glossaryKey: 'frontzahntrauma'),
        FormItem('z4.find.dysgnathia', 'Dysgnathie', kind: ItemKind.flag, glossaryKey: 'dysgnathie'),
        FormItem('z4.find.gingivitis', 'Zahnfleischbefund: Gingivitis', kind: ItemKind.flag, glossaryKey: 'gingivitis'),
        FormItem('z4.find.caries_risk', 'erhöhtes Kariesrisiko', kind: ItemKind.flag, glossaryKey: 'kariesrisiko'),
      ]),
      FormGroup('more', '', [FormItem('z4.find.more', 'Weitere Befunde', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('nutrition', 'Ernährung', [
        FormItem(
          'z4.anam.nutrition.sweet_bottle',
          'Saugerflasche mit gesüßten Getränken',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z4.anam.nutrition.sweet_bottle_day',
          'Saugerflasche mit gesüßten Getränken: tagsüber',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z4.anam.nutrition.sweet_bottle_night',
          'Saugerflasche mit gesüßten Getränken: nachts',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z4.anam.nutrition.snacks_count',
          'Anzahl von Zwischenmahlzeiten mit zuckerhaltigen/säurehaltigen Getränken/Nahrungsmitteln',
          kind: ItemKind.number,
        ),
      ]),
      FormGroup('habits', 'Gewohnheiten', [
        FormItem('z4.anam.habits.thumb', 'Daumen-/Fingerlutschen', kind: ItemKind.flag),
        FormItem('z4.anam.habits.pacifier', 'Beruhigungssauger', kind: ItemKind.flag),
        FormItem(
          'z4.anam.habits.infantile_swallow',
          'infantiles Schlucken',
          kind: ItemKind.flag,
          glossaryKey: 'infantiles_schlucken',
        ),
        FormItem('z4.anam.habits.speech_disorder', 'Sprechstörung', kind: ItemKind.flag),
      ]),
      FormGroup('care', 'Zahnpflege', [
        FormItem('z4.anam.care.insufficient', 'Zahnpflege nicht ausreichend', kind: ItemKind.flag),
      ]),
      FormGroup('fluoride', 'Fluoridanwendung', [
        FormItem(
          'z4.anam.fluoride.toothpaste',
          'Zahnpaste mit Fluorid',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
        ),
        FormItem(
          'z4.anam.fluoride.other_sources',
          'Andere Fluoridquellen',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridquellen',
        ),
        FormItem(
          'z4.anam.fluoride.group_varnish',
          'Fluoridlackanwendung in der Gruppenprophylaxe',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'gruppenprophylaxe',
        ),
      ]),
      FormGroup('notes', '', [FormItem('z4.anam.notes.notes', 'Besonderheiten', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    groups: [
      FormGroup('topics', '', [
        FormItem('z4.advice.topics.nutrition', 'Ernährungsberatung', kind: ItemKind.adviceTopic),
        FormItem('z4.advice.topics.hygiene', 'Mundhygieneberatung', kind: ItemKind.adviceTopic),
      ]),
    ],
  ),
  FormSection(
    id: 'measures',
    title: 'Maßnahmen in der Zahnarztpraxis',
    kind: SectionKind.other,
    groups: [
      FormGroup('main', '', [
        FormItem(
          'z4.measures.fluoride_varnish',
          'Fluoridlack appliziert',
          kind: ItemKind.flag,
          glossaryKey: 'fluoridlack',
        ),
        FormItem('z4.measures.treatment_needed', 'Behandlung notwendig', kind: ItemKind.flag),
      ]),
      FormGroup('remarks', '', [FormItem('z4.measures.remarks', 'Bemerkungen', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _z5 = [
  FormSection(
    id: 'find',
    title: 'Befunderhebung',
    kind: SectionKind.dentalFindings,
    instruction: 'Zutreffende Befunde bitte ankreuzen!',
    groups: [
      FormGroup('main', '', [
        FormItem('z5.find.plaque', 'Plaque', kind: ItemKind.flag, glossaryKey: 'plaque'),
        FormItem('z5.find.initial_lesion', 'kariöse Initialläsion', kind: ItemKind.flag, glossaryKey: 'initiallaesion'),
        FormItem('z5.find.carious_defect', 'kariöser Defekt', kind: ItemKind.flag, glossaryKey: 'karioeser_defekt'),
        FormItem('z5.find.destroyed_teeth', 'kariös zerstörte Zähne', kind: ItemKind.flag),
        FormItem('z5.find.mmh', 'Milchmolaren-Hypomineralisation', kind: ItemKind.flag, glossaryKey: 'mmh'),
        FormItem('z5.find.early_loss', 'vorzeitiger Zahnverlust', kind: ItemKind.flag),
        FormItem('z5.find.front_trauma', 'Frontzahntrauma', kind: ItemKind.flag, glossaryKey: 'frontzahntrauma'),
        FormItem('z5.find.dysgnathia', 'Dysgnathie', kind: ItemKind.flag, glossaryKey: 'dysgnathie'),
        FormItem('z5.find.gingivitis', 'Zahnfleischbefund: Gingivitis', kind: ItemKind.flag, glossaryKey: 'gingivitis'),
        FormItem('z5.find.caries_risk', 'erhöhtes Kariesrisiko', kind: ItemKind.flag, glossaryKey: 'kariesrisiko'),
      ]),
      FormGroup('more', '', [FormItem('z5.find.more', 'Weitere Befunde', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('nutrition', 'Ernährung', [
        FormItem(
          'z5.anam.nutrition.sweet_bottle',
          'Saugerflasche mit gesüßten Getränken',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z5.anam.nutrition.sweet_bottle_day',
          'Saugerflasche mit gesüßten Getränken: tagsüber',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z5.anam.nutrition.sweet_bottle_night',
          'Saugerflasche mit gesüßten Getränken: nachts',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z5.anam.nutrition.snacks_count',
          'Anzahl von Zwischenmahlzeiten mit zuckerhaltigen/säurehaltigen Getränken/Nahrungsmitteln',
          kind: ItemKind.number,
        ),
      ]),
      FormGroup('habits', 'Gewohnheiten', [
        FormItem('z5.anam.habits.thumb', 'Daumen-/Fingerlutschen', kind: ItemKind.flag),
        FormItem('z5.anam.habits.pacifier', 'Beruhigungssauger', kind: ItemKind.flag),
        FormItem(
          'z5.anam.habits.infantile_swallow',
          'infantiles Schlucken',
          kind: ItemKind.flag,
          glossaryKey: 'infantiles_schlucken',
        ),
        FormItem('z5.anam.habits.speech_disorder', 'Sprechstörung', kind: ItemKind.flag),
      ]),
      FormGroup('care', 'Zahnpflege', [
        FormItem('z5.anam.care.insufficient', 'Zahnpflege nicht ausreichend', kind: ItemKind.flag),
      ]),
      FormGroup('fluoride', 'Fluoridanwendung', [
        FormItem(
          'z5.anam.fluoride.toothpaste',
          'Zahnpaste mit Fluorid',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
        ),
        FormItem(
          'z5.anam.fluoride.other_sources',
          'Andere Fluoridquellen',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridquellen',
        ),
        FormItem(
          'z5.anam.fluoride.group_varnish',
          'Fluoridlackanwendung in der Gruppenprophylaxe',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'gruppenprophylaxe',
        ),
      ]),
      FormGroup('notes', '', [FormItem('z5.anam.notes.notes', 'Besonderheiten', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    groups: [
      FormGroup('topics', '', [
        FormItem('z5.advice.topics.nutrition', 'Ernährungsberatung', kind: ItemKind.adviceTopic),
        FormItem('z5.advice.topics.hygiene', 'Mundhygieneberatung', kind: ItemKind.adviceTopic),
      ]),
    ],
  ),
  FormSection(
    id: 'measures',
    title: 'Maßnahmen in der Zahnarztpraxis',
    kind: SectionKind.other,
    groups: [
      FormGroup('main', '', [
        FormItem(
          'z5.measures.fluoride_varnish',
          'Fluoridlack appliziert',
          kind: ItemKind.flag,
          glossaryKey: 'fluoridlack',
        ),
        FormItem('z5.measures.treatment_needed', 'Behandlung notwendig', kind: ItemKind.flag),
      ]),
      FormGroup('remarks', '', [FormItem('z5.measures.remarks', 'Bemerkungen', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _z6 = [
  FormSection(
    id: 'find',
    title: 'Befunderhebung',
    kind: SectionKind.dentalFindings,
    instruction: 'Zutreffende Befunde bitte ankreuzen!',
    groups: [
      FormGroup('main', '', [
        FormItem('z6.find.plaque', 'Plaque', kind: ItemKind.flag, glossaryKey: 'plaque'),
        FormItem('z6.find.caries_risk', 'erhöhtes Kariesrisiko', kind: ItemKind.flag, glossaryKey: 'kariesrisiko'),
        FormItem('z6.find.initial_lesion', 'kariöse Initialläsion', kind: ItemKind.flag, glossaryKey: 'initiallaesion'),
        FormItem('z6.find.carious_defect', 'kariöser Defekt', kind: ItemKind.flag, glossaryKey: 'karioeser_defekt'),
        FormItem('z6.find.destroyed_teeth', 'kariös zerstörte Zähne', kind: ItemKind.flag),
        FormItem('z6.find.mmh', 'Milchmolaren-Hypomineralisation', kind: ItemKind.flag, glossaryKey: 'mmh'),
        FormItem('z6.find.mih', 'Molaren-Inzisiven-Hypomineralisation', kind: ItemKind.flag, glossaryKey: 'mih'),
        FormItem('z6.find.early_loss', 'vorzeitiger Zahnverlust', kind: ItemKind.flag),
        FormItem('z6.find.front_trauma', 'Frontzahntrauma', kind: ItemKind.flag, glossaryKey: 'frontzahntrauma'),
        FormItem('z6.find.dysgnathia', 'Dysgnathie', kind: ItemKind.flag, glossaryKey: 'dysgnathie'),
        FormItem('z6.find.gingivitis', 'Zahnfleischbefund: Gingivitis', kind: ItemKind.flag, glossaryKey: 'gingivitis'),
      ]),
      FormGroup('more', '', [FormItem('z6.find.more', 'Weitere Befunde', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'anam',
    title: 'Anamnese',
    kind: SectionKind.anamnesis,
    instruction: 'Zutreffendes bitte ankreuzen!',
    groups: [
      FormGroup('nutrition', 'Ernährung', [
        FormItem(
          'z6.anam.nutrition.sweet_bottle',
          'Saugerflasche mit gesüßten Getränken',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z6.anam.nutrition.sweet_bottle_day',
          'Saugerflasche mit gesüßten Getränken: tagsüber',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z6.anam.nutrition.sweet_bottle_night',
          'Saugerflasche mit gesüßten Getränken: nachts',
          kind: ItemKind.flag,
          glossaryKey: 'nuckelflasche',
        ),
        FormItem(
          'z6.anam.nutrition.snacks_count',
          'Anzahl von Zwischenmahlzeiten mit zuckerhaltigen/säurehaltigen Getränken/Nahrungsmitteln',
          kind: ItemKind.number,
        ),
      ]),
      FormGroup('habits', 'Gewohnheiten', [
        FormItem('z6.anam.habits.thumb', 'Daumen-/Fingerlutschen', kind: ItemKind.flag),
        FormItem('z6.anam.habits.pacifier', 'Beruhigungssauger', kind: ItemKind.flag),
        FormItem(
          'z6.anam.habits.infantile_swallow',
          'infantiles Schlucken',
          kind: ItemKind.flag,
          glossaryKey: 'infantiles_schlucken',
        ),
        FormItem('z6.anam.habits.speech_disorder', 'Sprechstörung', kind: ItemKind.flag),
      ]),
      FormGroup('care', 'Zahnpflege', [
        FormItem('z6.anam.care.insufficient', 'Zahnpflege nicht ausreichend', kind: ItemKind.flag),
      ]),
      FormGroup('fluoride', 'Fluoridanwendung', [
        FormItem(
          'z6.anam.fluoride.toothpaste',
          'Zahnpaste mit Fluorid',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
        ),
        FormItem(
          'z6.anam.fluoride.other_sources',
          'Andere Fluoridquellen',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'fluoridquellen',
        ),
        FormItem(
          'z6.anam.fluoride.group_varnish',
          'Fluoridlackanwendung in der Gruppenprophylaxe',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'nicht bekannt'],
          glossaryKey: 'gruppenprophylaxe',
        ),
      ]),
      FormGroup('notes', '', [FormItem('z6.anam.notes.notes', 'Besonderheiten', kind: ItemKind.text)]),
    ],
  ),
  FormSection(
    id: 'advice',
    title: 'Beratung',
    kind: SectionKind.advice,
    groups: [
      FormGroup('topics', '', [
        FormItem('z6.advice.topics.nutrition', 'Ernährungsberatung', kind: ItemKind.adviceTopic),
        FormItem('z6.advice.topics.hygiene', 'Mundhygieneberatung', kind: ItemKind.adviceTopic),
      ]),
    ],
  ),
  FormSection(
    id: 'measures',
    title: 'Maßnahmen in der Zahnarztpraxis',
    kind: SectionKind.other,
    groups: [
      FormGroup('main', '', [
        FormItem(
          'z6.measures.fluoride_varnish',
          'Fluoridlack appliziert',
          kind: ItemKind.flag,
          glossaryKey: 'fluoridlack',
        ),
        FormItem('z6.measures.treatment_needed', 'Behandlung notwendig', kind: ItemKind.flag),
      ]),
      FormGroup('remarks', '', [FormItem('z6.measures.remarks', 'Bemerkungen', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _sPulsoxy = [
  FormSection(
    id: 'screening',
    title: 'Pulsoxymetrie-Screening (Messung am Fuß)',
    kind: SectionKind.screening,
    groups: [
      FormGroup('status', '', [
        FormItem(
          's_pulsoxy.status.prenatal_chd',
          'Kein Pulsoxymetrie-Screening bei pränatal diagnostiziertem kritischen Herzfehler',
          kind: ItemKind.flag,
          glossaryKey: 'kritischer_herzfehler',
        ),
        FormItem('s_pulsoxy.status.declined', 'Eltern wünschen keine Untersuchung', kind: ItemKind.flag),
      ]),
      FormGroup('first', 'Untersuchung erfolgt am', [
        FormItem('s_pulsoxy.first.date', 'Datum', kind: ItemKind.date),
        FormItem('s_pulsoxy.first.time', 'Uhrzeit', kind: ItemKind.text, hint: '(hh:mm)'),
        FormItem('s_pulsoxy.first.value', 'Messwert', kind: ItemKind.number, unit: '%', glossaryKey: 'pulsoxymetrie'),
        FormItem(
          's_pulsoxy.first.result',
          'Ergebnis',
          kind: ItemKind.choice,
          options: ['auffällig', 'unauffällig', 'kontrollbedürftig'],
        ),
      ]),
      FormGroup('control', 'Kontrollmessung erfolgt am', [
        FormItem('s_pulsoxy.control.date', 'Datum', kind: ItemKind.date),
        FormItem('s_pulsoxy.control.time', 'Uhrzeit', kind: ItemKind.text, hint: '(hh:mm)'),
        FormItem('s_pulsoxy.control.value', 'Messwert', kind: ItemKind.number, unit: '%', glossaryKey: 'pulsoxymetrie'),
        FormItem('s_pulsoxy.control.result', 'Ergebnis', kind: ItemKind.choice, options: ['auffällig', 'unauffällig']),
      ]),
      FormGroup('followup', 'Abklärung veranlasst', [
        FormItem('s_pulsoxy.followup.ordered', 'Abklärung veranlasst', kind: ItemKind.choice, options: ['ja', 'nein']),
        FormItem('s_pulsoxy.followup.date', 'Datum', kind: ItemKind.date),
      ]),
    ],
  ),
];

const List<FormSection> _sNbs = [
  FormSection(
    id: 'screening',
    title: 'Erweitertes Neugeborenen-Screening',
    kind: SectionKind.screening,
    groups: [
      FormGroup('status', '', [
        FormItem('s_nbs.status.declined', 'Eltern wünschen keine Untersuchung', kind: ItemKind.flag),
      ]),
      FormGroup('first', 'Blutabnahme erfolgt', [
        FormItem('s_nbs.first.date', 'Datum', kind: ItemKind.date, glossaryKey: 'neugeborenen_screening'),
        FormItem('s_nbs.first.time', 'Uhrzeit', kind: ItemKind.text, hint: '(hh:mm)'),
        FormItem(
          's_nbs.first.early',
          'Erstabnahme vor der vollendeten 36. Lebensstunde / Bei Geburt vor der vollendeten 32. Schwangerschaftswoche',
          kind: ItemKind.flag,
          glossaryKey: 'zweitscreening',
        ),
      ]),
      FormGroup('second', 'Zweite Blutabnahme erfolgt', [FormItem('s_nbs.second.date', 'Datum', kind: ItemKind.date)]),
      FormGroup('control', 'Kontrollblutabnahme bei auffälligem Befund', [
        FormItem('s_nbs.control.date', 'Datum', kind: ItemKind.date),
      ]),
      FormGroup('lab', '', [FormItem('s_nbs.lab.lab', 'Screeninglabor und Patientennummer', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _sCf = [
  FormSection(
    id: 'screening',
    title: 'Screening auf Mukoviszidose',
    kind: SectionKind.screening,
    groups: [
      FormGroup('status', '', [
        FormItem('s_cf.status.declined', 'Eltern wünschen keine Untersuchung', kind: ItemKind.flag),
      ]),
      FormGroup('combined', '', [
        FormItem(
          's_cf.combined.with_nbs',
          'Blutabnahme für das Mukoviszidose-Screening gemeinsam mit dem Erweiterten Neugeborenen-Screening erfolgt',
          kind: ItemKind.flag,
          glossaryKey: 'mukoviszidose',
        ),
      ]),
      FormGroup('separate', 'Getrennte Blutabnahme für das Mukoviszidose-Screening erfolgt', [
        FormItem('s_cf.separate.date', 'Datum', kind: ItemKind.date),
        FormItem('s_cf.separate.time', 'Uhrzeit', kind: ItemKind.text, hint: '(hh:mm)'),
      ]),
      FormGroup('lab', '', [FormItem('s_cf.lab.lab', 'Screeninglabor und Patientennummer', kind: ItemKind.text)]),
    ],
  ),
];

const List<FormSection> _sHearing = [
  FormSection(
    id: 'screening',
    title: 'Neugeborenen-Hörscreening',
    kind: SectionKind.screening,
    groups: [
      FormGroup('first', 'Erstuntersuchung', [
        FormItem(
          's_hearing.first.date',
          'durchgeführt am',
          kind: ItemKind.date,
          hint: 'mittels TEOAE oder AABR, in der Regel in den ersten drei Lebenstagen (max. drei Testversuche pro Ohr)',
        ),
        FormItem(
          's_hearing.first.risk_factors',
          'Risikofaktoren für konnatale Hörstörungen liegen vor',
          kind: ItemKind.choice,
          options: ['ja', 'nein'],
          glossaryKey: 'konnatale_hoerstoerung',
        ),
        FormItem(
          's_hearing.first.teoae_right',
          'TEOAE rechts',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'teoae',
        ),
        FormItem(
          's_hearing.first.teoae_left',
          'TEOAE links',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'teoae',
        ),
        FormItem(
          's_hearing.first.aabr_right',
          'AABR rechts',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'aabr',
        ),
        FormItem(
          's_hearing.first.aabr_left',
          'AABR links',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'aabr',
        ),
      ]),
      FormGroup('control', 'Kontrolluntersuchung', [
        FormItem(
          's_hearing.control.date',
          'durchgeführt am',
          kind: ItemKind.date,
          hint: 'bei auffälligem Erstbefund, mit der gleichen Methode wie bei der Erstuntersuchung, in der Regel bis U2, frühestens fünf Stunden nach der Erstuntersuchung (max. drei Testversuche pro Ohr)',
        ),
        FormItem(
          's_hearing.control.teoae_right',
          'TEOAE rechts',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'teoae',
        ),
        FormItem(
          's_hearing.control.teoae_left',
          'TEOAE links',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'teoae',
        ),
        FormItem(
          's_hearing.control.aabr_right',
          'AABR rechts',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'aabr',
        ),
        FormItem(
          's_hearing.control.aabr_left',
          'AABR links',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
          glossaryKey: 'aabr',
        ),
      ]),
      FormGroup('referral', 'Pädaudiologische Diagnostik', [
        FormItem(
          's_hearing.referral.date',
          'veranlasst am',
          kind: ItemKind.date,
          hint: 'bei auffälliger Kontrolluntersuchung',
          glossaryKey: 'paedaudiologie',
        ),
      ]),
      FormGroup('diagnostics', 'Ergebnisse der pädaudiologischen Diagnostik', [
        FormItem(
          's_hearing.diagnostics.date',
          'durchgeführt am',
          kind: ItemKind.date,
          hint: 'in der Regel bis zur 12. Lebenswoche',
          glossaryKey: 'paedaudiologie',
        ),
        FormItem(
          's_hearing.diagnostics.result_right',
          'Ergebnis rechts',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
        ),
        FormItem(
          's_hearing.diagnostics.result_left',
          'Ergebnis links',
          kind: ItemKind.choice,
          options: ['unauffällig', 'auffällig'],
        ),
      ]),
      FormGroup('discussion', 'Untersuchungsergebnisse und ggf. erforderliche Therapie mit den Eltern', [
        FormItem('s_hearing.discussion.date', 'besprochen am', kind: ItemKind.date),
      ]),
      FormGroup('status', '', [
        FormItem('s_hearing.status.declined', 'Eltern wünschen keine Untersuchung', kind: ItemKind.flag),
      ]),
    ],
  ),
];

const List<FormSection> _sHip = [
  FormSection(
    id: 'screening',
    title: 'Screening auf Hüftgelenksdysplasie und -luxation',
    kind: SectionKind.screening,
    groups: [
      FormGroup('anam', 'Anamnese', [
        FormItem('s_hip.anam.breech', 'Geburt aus Beckenendlage', kind: ItemKind.flag, glossaryKey: 'beckenendlage'),
        FormItem(
          's_hip.anam.family',
          'Hüftgelenksluxation bzw. Hüftgelenksdysplasie in Herkunftsfamilie',
          kind: ItemKind.flag,
          glossaryKey: 'hueftdysplasie',
        ),
        FormItem(
          's_hip.anam.malposition',
          'Stellungsanomalie bzw. Fehlbildungen',
          kind: ItemKind.flag,
          hint: '(insb. der Füße)',
        ),
      ]),
      FormGroup('clinical', '', [FormItem('s_hip.clinical.clinical_signs', 'Klinische Zeichen', kind: ItemKind.text)]),
      FormGroup('prior', 'A – Hüftsonographischer Vorbefund', [
        FormItem(
          's_hip.prior.present',
          'Hüftsonographischer Vorbefund',
          kind: ItemKind.choice,
          options: ['ja', 'nein', 'unbekannt'],
          glossaryKey: 'hueftsonographie',
        ),
        FormItem(
          's_hip.prior.type_left',
          'Hüfttyp (nach Graf) links',
          kind: ItemKind.text,
          glossaryKey: 'hueftyp_graf',
        ),
        FormItem(
          's_hip.prior.type_right',
          'Hüfttyp (nach Graf) rechts',
          kind: ItemKind.text,
          glossaryKey: 'hueftyp_graf',
        ),
        FormItem(
          's_hip.prior.alpha_left',
          'Alpha-Winkel links',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
        FormItem(
          's_hip.prior.alpha_right',
          'Alpha-Winkel rechts',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
        FormItem(
          's_hip.prior.beta_left',
          'Beta-Winkel links',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
        FormItem(
          's_hip.prior.beta_right',
          'Beta-Winkel rechts',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
      ]),
      FormGroup('current', 'B – Hüftsonographischer Befund in der 4.–5. Lebenswoche', [
        FormItem(
          's_hip.current.type_left',
          'Hüfttyp (nach Graf) links',
          kind: ItemKind.choice,
          options: ['Ia/Ib', 'IIa', 'IIc/D', 'IIIa', 'IIIb', 'IV'],
          glossaryKey: 'hueftyp_graf',
        ),
        FormItem(
          's_hip.current.type_right',
          'Hüfttyp (nach Graf) rechts',
          kind: ItemKind.choice,
          options: ['Ia/Ib', 'IIa', 'IIc/D', 'IIIa', 'IIIb', 'IV'],
          glossaryKey: 'hueftyp_graf',
        ),
        FormItem(
          's_hip.current.alpha_left',
          'Alpha-Winkel links',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
        FormItem(
          's_hip.current.alpha_right',
          'Alpha-Winkel rechts',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
        FormItem(
          's_hip.current.beta_left',
          'Beta-Winkel links',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
        FormItem(
          's_hip.current.beta_right',
          'Beta-Winkel rechts',
          kind: ItemKind.number,
          unit: 'Grad',
          glossaryKey: 'alpha_beta_winkel',
        ),
      ]),
      FormGroup('next', 'Weiteres Vorgehen', [
        FormItem('s_hip.next.control_sono', 'Kontrollsonographie', kind: ItemKind.flag),
        FormItem('s_hip.next.referral', 'Überweisung zur diagnostischen Abklärung', kind: ItemKind.flag),
        FormItem('s_hip.next.treatment', 'Behandlungsempfehlung', kind: ItemKind.flag),
      ]),
      FormGroup('signature', '', [FormItem('s_hip.signature.date', 'Datum', kind: ItemKind.date)]),
    ],
  ),
];
