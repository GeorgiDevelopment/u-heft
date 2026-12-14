import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/features/scan/domain/box_rect.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';

/// Ein erkannter Wert mit Sicherheit (0–1) für die Prüfansicht.
class Extracted<T> {
  const new(this.value, this.confidence);

  final T value;
  final double confidence;

  bool get isUncertain => confidence < 0.6;
}

class ExtractedPage {
  const new({
    this.date,
    this.weightG,
    this.lengthMm,
    this.headMm,
    this.firstName,
    this.lastName,
    this.birthDate,
    this.ignoredDate,
  });

  final Extracted<DateTime>? date;

  /// Gefundenes, aber unplausibles Datum (vor der Geburt oder in der Zukunft) –
  /// wird nicht übernommen, aber in der Prüfansicht erwähnt.
  final DateTime? ignoredDate;
  final Extracted<int>? weightG;
  final Extracted<int>? lengthMm;
  final Extracted<int>? headMm;
  final Extracted<String>? firstName;
  final Extracted<String>? lastName;
  final Extracted<DateTime>? birthDate;

  bool get isEmpty =>
      date == null && weightG == null && lengthMm == null && headMm == null && firstName == null && birthDate == null;
}

final _datePattern = RegExp(r'(?<!\d)(\d{1,2})\s*[.,/]\s*(\d{1,2})\s*[.,/]\s*(\d{4}|\d{2})(?!\d)');

/// Findet deutsche Datumsangaben (dd.mm.yyyy / dd.mm.yy).
List<DateTime> findDates(String text) {
  final result = <DateTime>[];
  for (final m in _datePattern.allMatches(text)) {
    final d = int.parse(m[1]!);
    final mo = int.parse(m[2]!);
    var y = int.parse(m[3]!);
    if (y < 100) y += 2000;
    if (d < 1 || d > 31 || mo < 1 || mo > 12 || y < 2000 || y > 2100) continue;
    final date = DateTime.utc(y, mo, d);
    if (date.month != mo) continue; // 31.02. o. ä.
    result.add(date);
  }
  return result;
}

/// Zahlen inkl. handschriftlich getrennter Ziffern („3 4 5 0“, „52,5“).
/// Umlaute auf Grundbuchstaben abbilden (gleiche Länge, damit Indizes passen).
String foldUmlauts(String s) => s.replaceAll('ä', 'a').replaceAll('ö', 'o').replaceAll('ü', 'u');

double? _parseNumber(String raw) {
  // Handschriftliche Ziffern in Kästchen: typische OCR-Verwechslungen
  // (l/I/|/! → 1, O/o → 0, S → 5, B → 8, Z → 2) nur zwischen bzw. neben Ziffern korrigieren.
  var cleaned = raw;
  for (var i = 0; i < 2; i++) {
    for (final (chars, digit) in const [('lI|!', '1'), ('Oo', '0'), ('Ss', '5'), ('B', '8'), ('Z', '2')]) {
      cleaned = cleaned.replaceAllMapped(
        RegExp('(?<=\\d\\s?)[$chars](?=\\s?\\d|\\s*\$)|(?<=^|\\s)[$chars](?=\\s?\\d)'),
        (_) => digit,
      );
    }
  }
  cleaned = cleaned.replaceAll(RegExp(r'(?<=\d)\s+(?=\d)'), '');
  final m = RegExp(r'\d+(?:[.,]\d+)?').firstMatch(cleaned);
  if (m == null) return null;
  return double.tryParse(m[0]!.replaceAll(',', '.'));
}

/// Nur für Tests.
double? parseOcrNumberForTest(String raw) => _parseNumber(raw);

class PageExtractor {
  const new();

  ExtractedPage extract(PageType type, OcrResult ocr, {DateTime? birthDate, DateTime? today}) {
    switch (type.section) {
      case PageSection.cover:
        return _cover(ocr);
      case PageSection.results:
      case PageSection.screening:
      case PageSection.dentalFindings:
        final def = type.examId == null ? null : examById[type.examId];
        final date = _date(ocr, birthDate: birthDate, today: today);
        final ignored = date == null ? findDates(ocr.text).firstOrNull : null;
        if (type.section != PageSection.results || def == null || !def.results.hasMeasurements) {
          return ExtractedPage(date: date, ignoredDate: ignored);
        }
        return ExtractedPage(
          date: date,
          ignoredDate: ignored,
          weightG: _weight(ocr, inKg: def.results.weightInKg),
          lengthMm: _cm(ocr, 'körperlänge', min: 30, max: 140),
          headMm: def.results.headCircumference ? _cm(ocr, 'kopfumfang', min: 25, max: 60) : null,
        );
      case PageSection.participationCard:
      case PageSection.info:
      case PageSection.notes:
      case PageSection.anamnesis:
      case PageSection.examination:
      case PageSection.advice:
      case PageSection.stoolCard:
      case PageSection.percentiles:
      case PageSection.unknown:
        return const ExtractedPage();
    }
  }

  // ------------------------------------------------------------ Datum

  Extracted<DateTime>? _date(OcrResult ocr, {DateTime? birthDate, DateTime? today}) {
    final upper = today ?? DateTime.now().toUtc();
    bool plausible(DateTime d) => !d.isAfter(upper) && (birthDate == null || !d.isBefore(dateOnly(birthDate)));
    // Bevorzugt das Datum beim Feld „Unterschrift und Datum“.
    final label = _findLabel(ocr, 'unterschrift und datum') ?? _findLabel(ocr, 'datum');
    if (label != null && ocr.hasGeometry) {
      for (final line in _valueCandidates(ocr, label.box!)) {
        final d = findDates(line.text).where(plausible).firstOrNull;
        if (d != null) return Extracted(d, 0.85);
      }
    }
    final all = findDates(ocr.text).where(plausible).toList()..sort();
    if (all.isEmpty) return null;
    return Extracted(all.last, all.length == 1 ? 0.7 : 0.45);
  }

  // -------------------------------------------------------- Körpermaße

  Extracted<int>? _weight(OcrResult ocr, {required bool inKg}) {
    final v = _numberNear(
      ocr,
      'körpergewicht',
      plausible: (n) {
        final g = inKg ? (n > 200 ? n : n * 1000) : (n < 50 ? n * 1000 : n);
        return g >= 400 && g <= 60000;
      },
    );
    if (v == null) return null;
    var (value, conf) = v;
    // Kontextabhängige Einheit; offensichtliche Verwechslungen korrigieren.
    var grams = inKg ? value * 1000 : value;
    if (!inKg && value < 50) grams = value * 1000;
    if (inKg && value > 200) grams = value;
    final ok = grams >= 400 && grams <= 60000;
    if (!ok) conf = 0.2;
    return Extracted(grams.round(), conf);
  }

  Extracted<int>? _cm(OcrResult ocr, String label, {required double min, required double max}) {
    final v = _numberNear(
      ocr,
      label,
      plausible: (n) => (n > max * 5 ? n / 10 : n) >= min && (n > max * 5 ? n / 10 : n) <= max,
    );
    if (v == null) return null;
    var (value, conf) = v;
    if (value > max * 5) value = value / 10; // „525“ statt „52,5“
    if (value < min || value > max) conf = 0.2;
    return Extracted((value * 10).round(), conf);
  }

  /// Zahl zum Label. Mit [plausible] zählt der nächste glaubwürdige Wert – Stempeltext
  /// (Telefonnummer, Hausnummer) zwischen Label und Kästchen wird so übersprungen.
  (double, double)? _numberNear(OcrResult ocr, String labelText, {bool Function(double)? plausible}) {
    final label = _findLabel(ocr, labelText);
    if (label == null) return null;
    // 1. Wert in derselben Zeile hinter dem Label („Körpergewicht in g 3280“).
    final norm = foldUmlauts(normalizeOcr(label.text));
    final idx = norm.indexOf(foldUmlauts(labelText));
    final rest = label.text.substring((idx + labelText.length).clamp(0, label.text.length));
    final afterUnit = rest.replaceFirst(RegExp(r'^\s*in\s*(kg|g|cm)\b', caseSensitive: false), '');
    final inline = _parseNumber(afterUnit);
    if (inline != null &&
        (plausible?.call(inline) ?? true) &&
        // Folgt auf die Zahl ein Wort, stammt sie vermutlich von einem Stempel („12345 Musterstadt“).
        !RegExp('[A-Za-zÄÖÜäöüß]{3,}').hasMatch(afterUnit) &&
        !RegExp('(körper|kopf)', caseSensitive: false).hasMatch(afterUnit.split(RegExp(r'\d')).first)) {
      return (inline, 0.75);
    }
    // 2. Geometrie: Kästchen unter dem Label.
    if (ocr.hasGeometry) {
      final lb = label.box!;
      final candidates = _valueCandidates(
        ocr,
        lb,
      ).where((c) => !_isLabel(c.text) && _parseNumber(c.text) != null).toList();
      if (candidates.isEmpty) return null;
      // Handschriftliche Ziffern in Einzelkästchen kommen oft als mehrere
      // Stücke („61“ „20“): alles in derselben Zeile unter dem Label verbinden.
      (double, double)? valueOf(OcrLine start) {
        final first = start.box!;
        final row = candidates.where((c) {
          final b = c.box!;
          final sameRow = _verticalOverlap(b, first) > 0.5;
          final underLabel = b.center.dx >= lb.left - lb.height && b.center.dx <= lb.right + lb.height;
          return sameRow && underLabel;
        }).toList()..sort((a, b) => a.box!.left.compareTo(b.box!.left));
        final n = _parseNumber((row.isEmpty ? [start] : row).map((c) => c.text).join(' '));
        return n == null ? null : (n, row.length > 1 ? 0.6 : 0.7);
      }

      final nearest = valueOf(candidates.first);
      if (plausible == null || (nearest != null && plausible(nearest.$1))) return nearest;
      for (final c in candidates.skip(1)) {
        final v = valueOf(c);
        if (v != null && plausible(v.$1)) return v;
      }
      return nearest;
    }
    // 3. Nur Text: nächste Zeile, die eine reine Zahl ist.
    final i = ocr.lines.indexOf(label);
    for (final l in ocr.lines.skip(i + 1).take(4)) {
      if (RegExp(r'^[\d\s.,]+$').hasMatch(l.text.trim())) {
        final n = _parseNumber(l.text);
        if (n != null) return (n, 0.5);
      }
    }
    return null;
  }

  // ---------------------------------------------------------- Deckblatt

  ExtractedPage _cover(OcrResult ocr) {
    String? valueFor(String label) {
      final line = ocr.lines
          .where((l) => RegExp('^$label\\b', caseSensitive: false).hasMatch(l.text.trim()))
          .firstOrNull;
      if (line == null) return null;
      final inline = line.text.trim().substring(label.length).replaceFirst(RegExp(r'^[\s:]+'), '').trim();
      if (inline.isNotEmpty) return inline;
      if (ocr.hasGeometry) {
        final b = line.box!;
        final right =
            ocr.lines
                .where(
                  (l) =>
                      l != line && !_isCoverLabel(l.text) && _verticalOverlap(l.box!, b) > 0.4 && l.box!.left > b.right,
                )
                .toList()
              ..sort((a, c) => a.box!.left.compareTo(c.box!.left));
        if (right.isNotEmpty) return right.first.text.trim();
        final below = _valueCandidates(ocr, b).where((l) => !_isCoverLabel(l.text)).firstOrNull;
        return below?.text.trim();
      }
      final i = ocr.lines.indexOf(line);
      final next = i + 1 < ocr.lines.length ? ocr.lines[i + 1].text.trim() : null;
      return next == null || _isCoverLabel(next) ? null : next;
    }

    final last = valueFor('Name');
    final first = valueFor('Vorname');
    final birthRaw = valueFor('Geburtstag');
    final birth = birthRaw == null ? null : findDates(birthRaw).firstOrNull;
    return ExtractedPage(
      lastName: last == null ? null : Extracted(last, 0.6),
      firstName: first == null ? null : Extracted(first, 0.6),
      birthDate: birth == null ? null : Extracted(birth, 0.7),
    );
  }

  static bool _isCoverLabel(String s) =>
      RegExp(r'^(name|vorname|geburtstag|kinderuntersuchungsheft)\b', caseSensitive: false).hasMatch(s.trim());

  // ------------------------------------------------------------ Hilfen

  /// Label-Suche tolerant gegenüber verlesenen Umlauten („Kopfümfang“) und
  /// einem einzelnen Lesefehler bei längeren Labels („Korpergewlcht“).
  OcrLine? _findLabel(OcrResult ocr, String label) {
    final p = foldOcr(label);
    return ocr.lines.where((l) => containsApprox(foldOcr(l.text), p, p.length >= 9 ? 1 : 0)).firstOrNull;
  }

  static bool _isLabel(String s) => RegExp('(körper|kopf|bmi|gewicht|länge|umfang)', caseSensitive: false).hasMatch(s);

  /// Zeilen direkt unter einem Label (innerhalb von drei Zeilenhöhen) und
  /// horizontal überlappend, sortiert nach Abstand.
  List<OcrLine> _valueCandidates(OcrResult ocr, BoxRect label) {
    final h = label.height;
    final candidates = ocr.lines.where((l) {
      final b = l.box!;
      if (b == label) return false;
      final below = b.top >= label.top + h * 0.5 && b.top <= label.bottom + h * 3;
      final overlap = b.right >= label.left - h && b.left <= label.right + h;
      return below && overlap;
    }).toList()..sort((a, b) => (a.box!.top - label.bottom).abs().compareTo((b.box!.top - label.bottom).abs()));
    return candidates;
  }

  static double _verticalOverlap(BoxRect a, BoxRect b) {
    final top = a.top > b.top ? a.top : b.top;
    final bottom = a.bottom < b.bottom ? a.bottom : b.bottom;
    final overlap = bottom - top;
    final minH = a.height < b.height ? a.height : b.height;
    return minH <= 0 ? 0 : (overlap / minH).clamp(0, 1).toDouble();
  }
}
