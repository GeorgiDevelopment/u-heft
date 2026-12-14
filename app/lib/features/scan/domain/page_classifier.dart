import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';

/// Grober Seitentyp – entscheidet, welche Werte extrahiert werden.
enum PageSection {
  cover('Deckblatt'),
  participationCard('Teilnahmekarte'),
  info('Elterninformation'),
  notes('Notizen'),
  anamnesis('Anamnese'),
  examination('Untersuchung'),
  advice('Beratung'),
  results('Ergebnisse'),
  dentalFindings('Zahnbefund'),
  screening('Früherkennung'),
  stoolCard('Stuhlfarbkarte'),
  percentiles('Perzentilkurven'),
  unknown('Unbekannt');

  new(this.label);

  final String label;
}

class PageType {
  const new(this.section, {this.examId, this.confidence = 0});

  final PageSection section;

  /// ID aus dem Untersuchungskatalog, falls erkennbar.
  final String? examId;

  /// 0–1, grobe Sicherheit der Erkennung.
  final double confidence;

  String get key => '${examId ?? '-'}/${section.name}';

  @override
  String toString() => 'PageType($key, ${confidence.toStringAsFixed(2)})';
}

/// Normalisiert OCR-Text: Gedankenstriche, Leerzeichen, Groß/Klein.
String normalizeOcr(String s) =>
    s.replaceAll(RegExp('[–—‐‑−]'), '-').replaceAll('­', '').replaceAll(RegExp(r'[ \t]+'), ' ').toLowerCase();

/// Für den Vergleich: Umlaute und ß falten, Zeilenumbrüche zu Leerzeichen –
/// so werden Phrasen auch gefunden, wenn die Texterkennung sie umbricht.
String foldOcr(String s) =>
    normalizeOcr(s)
        .replaceAll('ä', 'a')
        .replaceAll('ö', 'o')
        .replaceAll('ü', 'u')
        .replaceAll('ß', 'ss')
        .replaceAll(RegExp(r'\s+'), ' ');

/// Zeitraum wie „3.–10. Lebenstag“; auch mit Komma statt Punkt und getrenntem „Lebens-monat“.
final _periodPattern = RegExp(r'(\d{1,2})\s*[.,]?\s*-\s*(\d{1,2})\s*[.,]\s*lebens\s*-?\s*(tag|woche|monat)');

/// Häufige Lesefehler in Zahlen: l/I/| → 1, O/o → 0 (nur direkt neben Ziffern).
String _fixDigits(String s) => s
    .replaceAllMapped(RegExp(r'(?<=\d)[li|]|[li|](?=\d)'), (_) => '1')
    .replaceAllMapped(RegExp(r'(?<=\d)o|o(?=\d)'), (_) => '0');

/// Sucht [pattern] in [text] mit höchstens [maxErrors] Tippfehlern (Einfügen,
/// Löschen, Ersetzen) – approximative Teilstringsuche nach Sellers.
bool containsApprox(String text, String pattern, int maxErrors) {
  if (maxErrors <= 0) return text.contains(pattern);
  final m = pattern.length;
  var prev = List<int>.generate(m + 1, (i) => i);
  var cur = List<int>.filled(m + 1, 0);
  for (var j = 0; j < text.length; j++) {
    cur[0] = 0;
    final c = text.codeUnitAt(j);
    for (var i = 1; i <= m; i++) {
      final cost = pattern.codeUnitAt(i - 1) == c ? 0 : 1;
      final a = prev[i - 1] + cost;
      final b = prev[i] + 1;
      final d = cur[i - 1] + 1;
      cur[i] = a < b ? (a < d ? a : d) : (b < d ? b : d);
    }
    if (cur[m] <= maxErrors) return true;
    final t = prev;
    prev = cur;
    cur = t;
  }
  return false;
}

/// Zeitraum → Untersuchung, z. B. `3-10-tag` → `U2`. Die Zeiträume sind im
/// Heft eindeutig – das macht die Erkennung robust gegen Fehler beim „U“.
final Map<String, String> _periodToExam = () {
  final map = <String, String>{};
  for (final e in examCatalog) {
    final m = _periodPattern.firstMatch(normalizeOcr(e.periodLabel));
    if (m != null && e.inBooklet && !e.isScreening) map['${m[1]}-${m[2]}-${m[3]}'] = e.id;
  }
  return map;
}();

class PageClassifier {
  const new();

  PageType classify(OcrResult ocr) {
    final text = normalizeOcr(ocr.text);
    final folded = foldOcr(ocr.text);
    final cache = <String, bool>{};
    // Tolerant gegenüber einzelnen Lesefehlern: etwa ein Fehler je 7 Zeichen.
    bool has(String s) => cache.putIfAbsent(s, () {
      final p = foldOcr(s);
      return folded.contains(p) || (p.length >= 7 && containsApprox(folded, p, p.length ~/ 7));
    });

    if (has('perzentilkurven') || has('perzentilkurve')) {
      return const PageType(PageSection.percentiles, confidence: 0.9);
    }
    if (has('teilnahmekarte') && has('teilnahmebest')) {
      return const PageType(PageSection.participationCard, confidence: 0.9);
    }
    if (has('bitte bringen sie ihr kind zur untersuchung')) {
      return PageType(PageSection.cover, confidence: has('geburtstag') ? 0.95 : 0.7);
    }
    if (has('beobachten sie die stuhlfarbe')) return const PageType(PageSection.stoolCard, confidence: 0.9);

    if (has('spezielle früherkennung')) {
      final id = has('hörscreening') || has('teoae')
          ? 'S_HEARING'
          : has('screening auf mukoviszidose') || has('mukoviszidose-screening')
          ? 'S_CF'
          : has('hüftgelenksdysplasie') || has('hüftsonographi')
          ? 'S_HIP'
          : has('pulsoxymetrie')
          ? 'S_PULSOXY'
          : has('neugeborenen-screening')
          ? 'S_NBS'
          : null;
      return PageType(PageSection.screening, examId: id, confidence: id == null ? 0.4 : 0.9);
    }

    final examId = _detectExam(text, folded);
    final section = _detectSection(has, examId);
    final confidence = switch ((examId != null, section != PageSection.unknown)) {
      (true, true) => 0.9,
      (true, false) => 0.6,
      (false, true) => 0.4,
      (false, false) => 0.1,
    };
    return PageType(section, examId: examId, confidence: confidence);
  }

  String? _detectExam(String text, String folded) {
    if (containsApprox(folded, 'neugeborenen-erstuntersuchung', 3)) return 'U1';
    for (final m in _periodPattern.allMatches(_fixDigits(folded))) {
      final id = _periodToExam['${m[1]}-${m[2]}-${m[3]}'];
      if (id != null) return id;
    }
    // Fallback: einzelnes Kürzel wie „U7a“ oder „Z3“ als eigene Zeile.
    final token = RegExp(r'(^|\n)\s*(u\s?[1-9]a?|z\s?[1-6])\s*($|\n)').firstMatch(text);
    if (token != null) {
      final raw = token[2]!.replaceAll(' ', '');
      final id = raw.startsWith('u') ? 'U${raw.substring(1)}' : 'Z${raw.substring(1)}';
      return examById.containsKey(id) ? id : null;
    }
    return null;
  }

  PageSection _detectSection(bool Function(String) has, String? examId) {
    final dental = examId != null && examId.startsWith('Z');
    if (has('elterninformation')) return PageSection.info;
    if (has('hier können sie ihre notizen')) return PageSection.notes;
    if (dental) {
      if (has('befunderhebung')) return PageSection.dentalFindings;
      if (has('unterschrift und datum') || has('maßnahmen in der zahnarztpraxis')) return PageSection.results;
      if (has('anamnese')) return PageSection.anamnesis;
      return PageSection.unknown;
    }
    if (has('ergebnisse') && (has('körpermaße') || has('gesamtergebnis'))) {
      return PageSection.results;
    }
    if (examId == 'U1' && has('körperliche untersuchung')) return PageSection.results;
    if (has('anamnese')) return PageSection.anamnesis;
    if (has('beratung vor allem') || has('eltern sind unzufrieden')) return PageSection.advice;
    if (has('nur auffälligkeiten ankreuzen') || has('untersuchung')) return PageSection.examination;
    return PageSection.unknown;
  }
}
