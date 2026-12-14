import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/features/scan/domain/box_rect.dart';
import 'package:uheft/features/scan/domain/extractors.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';

/// Erwartete Untersuchung je Seite der Blanko-Vorlage (Seitenzahl im PDF).
String? expectedExam(int page) {
  const ranges = <(int, int, String)>[
    (6, 8, 'U1'),
    (9, 9, 'S_PULSOXY'),
    (10, 10, 'S_NBS'),
    (11, 11, 'S_CF'),
    (12, 12, 'S_HEARING'),
    (13, 17, 'U2'),
    (19, 24, 'U3'),
    (25, 25, 'S_HIP'),
    (26, 31, 'U4'),
    (32, 37, 'U5'),
    (38, 43, 'U6'),
    (44, 49, 'U7'),
    (50, 55, 'U7a'),
    (56, 61, 'U8'),
    (62, 67, 'U9'),
    (68, 71, 'Z1'),
    (72, 75, 'Z2'),
    (76, 79, 'Z3'),
    (80, 83, 'Z4'),
    (84, 87, 'Z5'),
    (88, 91, 'Z6'),
  ];
  for (final (from, to, id) in ranges) {
    if (page >= from && page <= to) return id;
  }
  return null;
}

const resultPages = {8, 17, 24, 31, 37, 43, 49, 55, 61, 67, 71, 75, 79, 83, 87, 91};

void main() {
  final fixture = jsonDecode(File('test/fixtures/heft_pages.json').readAsStringSync()) as Map<String, dynamic>;
  final pages = {
    for (final p in fixture['pages'] as List<dynamic>)
      (p as Map<String, dynamic>)['page'] as int: OcrResult.fromText(p['text'] as String),
  };
  const classifier = PageClassifier();

  group('Seitenerkennung mit allen Seiten der Vorlage', () {
    for (final entry in pages.entries) {
      final page = entry.key;
      final expected = expectedExam(page);
      if (expected == null) continue;
      test('Seite $page → $expected', () {
        final type = classifier.classify(entry.value);
        expect(type.examId, expected);
        if (resultPages.contains(page)) expect(type.section, PageSection.results);
        if (!resultPages.contains(page)) expect(type.section, isNot(PageSection.results));
      });
    }

    test('Sonderseiten', () {
      expect(classifier.classify(pages[1]!).section, PageSection.cover);
      expect(classifier.classify(pages[2]!).section, PageSection.participationCard);
      expect(classifier.classify(pages[18]!).section, PageSection.stoolCard);
      expect(classifier.classify(pages[17]!).section, PageSection.results);
    });

    test('robust gegen OCR-Varianten', () {
      final t = classifier.classify(
        OcrResult.fromText('U7a 34. - 36. Lebensmonat\nErgebnisse\nKörpermaße: Körpergewicht in kg'),
      );
      expect(t.examId, 'U7a');
      expect(t.section, PageSection.results);
      // „U“ als „0“ gelesen – der Zeitraum genügt.
      expect(classifier.classify(OcrResult.fromText('06 10.-12. Lebensmonat\nAnamnese')).examId, 'U6');
    });
  });

  group('Werte aus einer ausgefüllten Ergebnisseite', () {
    const extractor = PageExtractor();
    final birth = DateTime.utc(2026, 1, 10);
    final today = DateTime.utc(2026, 10, 2);

    test('nur Text: Zahlen in der Zeile nach dem Label', () {
      final ocr = OcrResult.fromText(
        'U4 3.– 4. Lebensmonat\nErgebnisse\nKörpermaße:\nKörpergewicht in g\n5 8 9 0\nKörperlänge in cm\n62,5\n'
        'Kopfumfang in cm\n41\nGesamtergebnis:\nStempel Unterschrift und Datum:\n14.04.2026',
      );
      final type = classifier.classify(ocr);
      final x = extractor.extract(type, ocr, birthDate: birth, today: today);
      expect(x.weightG?.value, 5890);
      expect(x.lengthMm?.value, 625);
      expect(x.headMm?.value, 410);
      expect(x.date?.value, DateTime.utc(2026, 4, 14));
    });

    test('mit Geometrie: Werte in den Kästchen unter den Labels', () {
      const ocr = OcrResult([
        OcrLine('U7 21.– 24. Lebensmonat', BoxRect.fromLTWH(20, 10, 300, 20)),
        OcrLine('Ergebnisse', BoxRect.fromLTWH(20, 60, 150, 30)),
        OcrLine('Körpermaße:', BoxRect.fromLTWH(20, 200, 90, 18)),
        OcrLine('Körpergewicht in kg', BoxRect.fromLTWH(160, 200, 140, 18)),
        OcrLine('Körperlänge in cm', BoxRect.fromLTWH(340, 200, 130, 18)),
        OcrLine('Kopfumfang in cm', BoxRect.fromLTWH(500, 200, 120, 18)),
        OcrLine('12,4', BoxRect.fromLTWH(170, 228, 60, 20)),
        OcrLine('86', BoxRect.fromLTWH(360, 228, 40, 20)),
        OcrLine('48', BoxRect.fromLTWH(520, 228, 40, 20)),
        OcrLine('Unterschrift und Datum:', BoxRect.fromLTWH(330, 700, 200, 18)),
        OcrLine('03.11.2027', BoxRect.fromLTWH(340, 740, 120, 22)),
        OcrLine('15.01.2026', BoxRect.fromLTWH(20, 900, 120, 22)),
      ]);
      final type = classifier.classify(ocr);
      final x = extractor.extract(type, ocr, birthDate: birth, today: DateTime.utc(2028));
      expect(x.weightG?.value, 12400);
      expect(x.lengthMm?.value, 860);
      expect(x.headMm?.value, 480);
      expect(x.date?.value, DateTime.utc(2027, 11, 3));
    });

    test('unplausible Werte werden als unsicher markiert', () {
      final ocr = OcrResult.fromText(
        'U2 3.– 10. Lebenstag\nErgebnisse\nKörpermaße:\nKörpergewicht in g\n99999\nGesamtergebnis:',
      );
      final x = extractor.extract(classifier.classify(ocr), ocr, birthDate: birth, today: today);
      expect(x.weightG?.isUncertain, isTrue);
    });

    test('Datum in der Zukunft oder vor der Geburt wird ignoriert', () {
      final ocr = OcrResult.fromText('U2 3.– 10. Lebenstag\nErgebnisse\nGesamtergebnis\n01.01.2025\n31.12.2030');
      final x = extractor.extract(classifier.classify(ocr), ocr, birthDate: birth, today: today);
      expect(x.date, isNull);
      expect(x.ignoredDate, DateTime.utc(2025), reason: 'wird in der Prüfansicht erwähnt');
    });
  });

  group('Deckblatt', () {
    test('Name, Vorname und Geburtstag in derselben Zeile', () {
      final ocr = OcrResult.fromText(
        'Name Mustermann\nVorname Mia\nGeburtstag 10.01.2026\nKinderuntersuchungsheft\nBitte bringen Sie Ihr Kind zur Untersuchung:',
      );
      final type = const PageClassifier().classify(ocr);
      expect(type.section, PageSection.cover);
      final x = const PageExtractor().extract(type, ocr);
      expect(x.lastName?.value, 'Mustermann');
      expect(x.firstName?.value, 'Mia');
      expect(x.birthDate?.value, DateTime.utc(2026, 1, 10));
    });

    test('Werte rechts neben den Labels (Geometrie)', () {
      const ocr = OcrResult([
        OcrLine('Name', BoxRect.fromLTWH(20, 20, 50, 16)),
        OcrLine('Schmidt', BoxRect.fromLTWH(140, 18, 90, 20)),
        OcrLine('Vorname', BoxRect.fromLTWH(20, 60, 70, 16)),
        OcrLine('Ben', BoxRect.fromLTWH(140, 58, 50, 20)),
        OcrLine('Geburtstag', BoxRect.fromLTWH(20, 100, 80, 16)),
        OcrLine('2.3.26', BoxRect.fromLTWH(140, 98, 70, 20)),
        OcrLine('Kinderuntersuchungsheft', BoxRect.fromLTWH(20, 200, 300, 30)),
        OcrLine('Bitte bringen Sie Ihr Kind zur Untersuchung:', BoxRect.fromLTWH(20, 300, 300, 16)),
      ]);
      final x = const PageExtractor().extract(const PageClassifier().classify(ocr), ocr);
      expect(x.lastName?.value, 'Schmidt');
      expect(x.firstName?.value, 'Ben');
      expect(x.birthDate?.value, DateTime.utc(2026, 3, 2));
    });

    test('leeres Blanko-Deckblatt liefert keine falschen Namen', () {
      final x = const PageExtractor().extract(const PageClassifier().classify(pages[1]!), pages[1]!);
      expect(x.firstName, isNull);
      expect(x.birthDate, isNull);
    });
  });

  test('findDates', () {
    expect(findDates('am 3.4.26 und 31.02.2026 und 12/05/2027'), [DateTime.utc(2026, 4, 3), DateTime.utc(2027, 5, 12)]);
  });

  test('handschriftliche Ziffern mit OCR-Verwechslungen', () {
    expect(parseOcrNumberForTest('5 l 9 0'), 5190);
    expect(parseOcrNumberForTest('5 I 9 0'), 5190);
    expect(parseOcrNumberForTest('l 2 O'), 120);
    expect(parseOcrNumberForTest('4 |'), 41);
    expect(parseOcrNumberForTest('62,5'), 62.5);
    expect(parseOcrNumberForTest('Körperlänge in cm'), isNull);
  });

  group('Zeilen und Wörter mit zusammengefassten Spalten', () {
    // Zeilen und Wörter wie vom Pixel 8 geliefert (Bildbreite ~1800 px).
    const lines = [
      OcrLine('U4 3.-4. Lebensmonat', BoxRect.fromLTRB(225, 48, 829, 109)),
      OcrLine('Ergebnisse', BoxRect.fromLTRB(189, 278, 543, 354)),
      OcrLine(
        'Körpermaße: Körpergewicht in g Körperlänge in cm Kopfümfang in cm',
        BoxRect.fromLTRB(185, 713, 1616, 757),
      ),
      OcrLine('59 30 60 42', BoxRect.fromLTRB(596, 782, 1492, 829)),
      OcrLine('Gesamtergebnis: / keine Auffälligkeiten', BoxRect.fromLTRB(243, 909, 1328, 964)),
      OcrLine('Stempel Unterschrift und Datum:', BoxRect.fromLTRB(184, 2160, 1334, 2205)),
      OcrLine('Dr. Sonnenschein 25.06.2026', BoxRect.fromLTRB(241, 2316, 1332, 2363)),
    ];
    const words = [
      OcrLine('U4', BoxRect.fromLTRB(225, 48, 330, 109)),
      OcrLine('3.-4.', BoxRect.fromLTRB(450, 60, 540, 100)),
      OcrLine('Lebensmonat', BoxRect.fromLTRB(555, 60, 829, 100)),
      OcrLine('Ergebnisse', BoxRect.fromLTRB(189, 278, 543, 354)),
      OcrLine('Körpermaße:', BoxRect.fromLTRB(185, 713, 400, 757)),
      OcrLine('Körpergewicht', BoxRect.fromLTRB(530, 713, 760, 757)),
      OcrLine('in', BoxRect.fromLTRB(772, 713, 800, 757)),
      OcrLine('g', BoxRect.fromLTRB(812, 713, 836, 757)),
      OcrLine('Körperlänge', BoxRect.fromLTRB(932, 713, 1130, 757)),
      OcrLine('in', BoxRect.fromLTRB(1142, 713, 1170, 757)),
      OcrLine('cm', BoxRect.fromLTRB(1182, 713, 1230, 757)),
      OcrLine('Kopfümfang', BoxRect.fromLTRB(1318, 713, 1500, 757)),
      OcrLine('in', BoxRect.fromLTRB(1512, 713, 1540, 757)),
      OcrLine('cm', BoxRect.fromLTRB(1552, 713, 1616, 757)),
      // Gewicht wie auf dem Pixel 8 erkannt: zwei Stücke mit großer Lücke.
      OcrLine('59', BoxRect.fromLTRB(596, 782, 670, 829)),
      OcrLine('30', BoxRect.fromLTRB(726, 783, 822, 828)),
      OcrLine('60', BoxRect.fromLTRB(1040, 782, 1120, 829)),
      OcrLine('42', BoxRect.fromLTRB(1420, 782, 1492, 829)),
      OcrLine('Stempel', BoxRect.fromLTRB(184, 2160, 330, 2205)),
      OcrLine('Unterschrift', BoxRect.fromLTRB(920, 2160, 1120, 2205)),
      OcrLine('und', BoxRect.fromLTRB(1132, 2160, 1190, 2205)),
      OcrLine('Datum:', BoxRect.fromLTRB(1202, 2160, 1334, 2205)),
      OcrLine('Dr.', BoxRect.fromLTRB(241, 2316, 300, 2363)),
      OcrLine('Sonnenschein', BoxRect.fromLTRB(312, 2316, 560, 2363)),
      OcrLine('25.06.2026', BoxRect.fromLTRB(1040, 2316, 1332, 2363)),
    ];

    test('Zeilen werden an Spaltengrenzen getrennt', () {
      final split = splitLinesAtGaps(lines, words).map((l) => l.text).toList();
      expect(
        split,
        containsAll(['Körpergewicht in g', 'Körperlänge in cm', 'Kopfümfang in cm', '59', '30', '60', '42']),
      );
      expect(split, contains('25.06.2026'));
      expect(split, contains('Dr. Sonnenschein'));
    });

    test('Werte werden der richtigen Spalte zugeordnet', () {
      final ocr = OcrResult(splitLinesAtGaps(lines, words));
      final type = const PageClassifier().classify(ocr);
      expect(type.examId, 'U4');
      expect(type.section, PageSection.results);
      final x = const PageExtractor().extract(
        type,
        ocr,
        birthDate: DateTime.utc(2026, 3, 15),
        today: DateTime.utc(2026, 10, 2),
      );
      expect(x.weightG?.value, 5930);
      expect(x.lengthMm?.value, 600);
      expect(x.headMm?.value, 420);
      expect(x.date?.value, DateTime.utc(2026, 6, 25));
    });
  });

  group('PaddleOCR-Ausgabe (Android, schräges Foto nach Zuschnitt)', () {
    OcrResult load(String name) {
      final json = jsonDecode(File('test/fixtures/$name.json').readAsStringSync()) as List<dynamic>;
      return OcrResult([
        for (final l in json.cast<Map<String, dynamic>>())
          OcrLine(
            l['text'] as String,
            BoxRect.fromLTRB(
              (l['l'] as num).toDouble(),
              (l['t'] as num).toDouble(),
              (l['r'] as num).toDouble(),
              (l['b'] as num).toDouble(),
            ),
          ),
      ]);
    }

    test('U4: Seite, Datum und Körpermaße', () {
      final ocr = load('paddle_u4_photo');
      final type = const PageClassifier().classify(ocr);
      expect(type.examId, 'U4');
      expect(type.section, PageSection.results);
      final x = const PageExtractor().extract(
        type,
        ocr,
        birthDate: DateTime.utc(2026, 3, 30),
        today: DateTime.utc(2026, 10, 3),
      );
      expect(x.weightG?.value, 5890);
      expect(x.lengthMm?.value, 600);
      expect(x.headMm?.value, 410);
      expect(x.date?.value, DateTime.utc(2026, 7, 20));
    });

    test('U2: Gewicht und Länge', () {
      final ocr = load('paddle_u2_photo');
      final type = const PageClassifier().classify(ocr);
      expect(type.examId, 'U2');
      expect(type.section, PageSection.results);
      final x = const PageExtractor().extract(
        type,
        ocr,
        birthDate: DateTime.utc(2026, 3, 30),
        today: DateTime.utc(2026, 10, 3),
      );
      expect(x.weightG?.value, 3280);
      expect(x.lengthMm?.value, 510);
    });
  });

  group('Stempel über den Werten', () {
    const extractor = PageExtractor();
    final birth = DateTime.utc(2026, 1, 10);
    final today = DateTime.utc(2026, 10, 2);

    OcrResult page(List<OcrLine> extra) => OcrResult([
      const OcrLine('U4 3.– 4. Lebensmonat', BoxRect.fromLTWH(20, 10, 300, 20)),
      const OcrLine('Ergebnisse', BoxRect.fromLTWH(20, 60, 150, 30)),
      const OcrLine('Körpermaße:', BoxRect.fromLTWH(20, 200, 90, 18)),
      const OcrLine('Körpergewicht in g', BoxRect.fromLTWH(160, 200, 140, 18)),
      const OcrLine('Körperlänge in cm', BoxRect.fromLTWH(340, 200, 130, 18)),
      const OcrLine('Kopfumfang in cm', BoxRect.fromLTWH(500, 200, 120, 18)),
      const OcrLine('5890', BoxRect.fromLTWH(170, 236, 60, 20)),
      const OcrLine('60', BoxRect.fromLTWH(360, 236, 40, 20)),
      const OcrLine('41', BoxRect.fromLTWH(520, 236, 40, 20)),
      ...extra,
    ]);

    test('eine Zahl des Stempels zwischen Label und Kästchen wird übersprungen', () {
      final ocr = page([const OcrLine('Tel. 01234 567890', BoxRect.fromLTWH(150, 222, 180, 22))]);
      final x = extractor.extract(const PageClassifier().classify(ocr), ocr, birthDate: birth, today: today);
      expect(x.weightG?.value, 5890);
      expect(x.weightG?.isUncertain, isFalse);
    });

    test('Stempeltext in der Zeile des Labels gilt nicht als Wert', () {
      final ocr = OcrResult([
        for (final l in page(const []).lines)
          if (l.text == 'Körpergewicht in g') OcrLine('Körpergewicht in g 12345 Musterstadt', l.box) else l,
      ]);
      final x = extractor.extract(const PageClassifier().classify(ocr), ocr, birthDate: birth, today: today);
      expect(x.weightG?.value, 5890);
    });

    test('ohne glaubwürdigen Wert bleibt der nächste und ist unsicher', () {
      final ocr = OcrResult([
        for (final l in page(const []).lines)
          if (l.text != '5890') l,
        const OcrLine('Tel. 01234 567890', BoxRect.fromLTWH(150, 222, 180, 22)),
      ]);
      final x = extractor.extract(const PageClassifier().classify(ocr), ocr, birthDate: birth, today: today);
      expect(x.weightG?.isUncertain, isTrue);
    });
  });

  group('Tolerante Erkennung', () {
    test('ungefähre Teilstringsuche', () {
      expect(containsApprox('relevante anamnestische ergebnisse', 'ergebnise', 1), isTrue);
      expect(containsApprox('korpermasse', 'kopfumfang', 1), isFalse);
      expect(containsApprox('abc', 'abc', 0), isTrue);
    });

    test('verlesene Wörter, fehlende Umlaute und Umbrüche', () {
      final type = const PageClassifier().classify(
        OcrResult.fromText('U4\n3, - 4. Lebens-\nmonat\nErgebnlsse\nKorpermasse:\nKorpergewicht in g\n5890'),
      );
      expect(type.examId, 'U4');
      expect(type.section, PageSection.results);
    });

    test('Zeitraum mit verlesenen Ziffern', () {
      final type = const PageClassifier().classify(OcrResult.fromText('l0.- 12. Lebensmonat\nAnamnese'));
      expect(type.examId, 'U6');
      expect(type.section, PageSection.anamnesis);
    });

    test('Ziffern-Verwechslungen in Zahlen', () {
      expect(parseOcrNumberForTest('3 2 S 0'), 3250);
      expect(parseOcrNumberForTest('5l9O'), 5190);
      expect(parseOcrNumberForTest('B2'), 82);
      expect(parseOcrNumberForTest('Z5'), 25);
    });
  });
}
