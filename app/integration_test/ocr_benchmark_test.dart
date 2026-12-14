// OCR-Messung auf dem Gerät/Emulator: erkennt alle Bilder aus dem internen
// App-Verzeichnis `files/ocr_bench/` und vergleicht Seitentyp, Untersuchung und
// Körpermaße mit den Sollwerten.
//
//   app/tool/ocr_bench.sh push <bilder-verzeichnis>
//   app/tool/ocr_bench.sh run
//   app/tool/ocr_bench.sh pull <ziel-verzeichnis>
//
// Die rohen OCR-Ergebnisse landen als JSON in `ocr_bench/out/` (Fixtures).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uheft/features/scan/data/platform_recognizer.dart';
import 'package:uheft/features/scan/domain/extractors.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';

/// Sollwerte je Datei: Untersuchung, Abschnitt, Gewicht (g), Länge/Kopf (mm).
const _expected = <String, (String?, PageSection, int?, int?, int?)>{
  'page1': (null, PageSection.cover, null, null, null),
  'page7': ('U1', PageSection.anamnesis, null, null, null),
  'page8': ('U1', PageSection.results, null, null, null),
  'page14': ('U2', PageSection.notes, null, null, null),
  'page17': ('U2', PageSection.results, null, null, null),
  'page21': ('U3', PageSection.anamnesis, null, null, null),
  'page24': ('U3', PageSection.results, null, null, null),
  'page28': ('U4', PageSection.anamnesis, null, null, null),
  'page31': ('U4', PageSection.results, null, null, null),
  'page40': ('U6', PageSection.anamnesis, null, null, null),
  'page43': ('U6', PageSection.results, null, null, null),
  'page58': ('U8', PageSection.anamnesis, null, null, null),
  'page70': ('Z1', PageSection.anamnesis, null, null, null),
  'page71': ('Z1', PageSection.results, null, null, null),
  'u2_filled': ('U2', PageSection.results, 3450, 520, 350),
  'u4_filled': ('U4', PageSection.results, 6120, 610, 400),
  'u2_photo': ('U2', PageSection.results, 3450, 520, 350),
  'u4_photo': ('U4', PageSection.results, 6120, 610, 400),
  'u2_hard': ('U2', PageSection.results, 3450, 520, 350),
  'u4_hard': ('U4', PageSection.results, 6120, 610, 400),
  // Stempel und Aufkleber (tool/ocr_testpages.py)
  'stempel_violett': ('U4', PageSection.results, 6120, 610, 400),
  'stempel_blau': ('U4', PageSection.results, 6120, 610, 400),
  'stempel_rot_rund': ('U4', PageSection.results, 6120, 610, 400),
  'stempel_blau_photo': ('U4', PageSection.results, 6120, 610, 400),
  'stempel_rot_rund_photo': ('U4', PageSection.results, 6120, 610, 400),
  'aufkleber': ('U4', PageSection.results, 6120, 610, 400),
  'aufkleber_photo': ('U4', PageSection.results, 6120, 610, 400),
};

/// Begriffe, die der Text einer Datei enthalten soll (Stempel, Aufkleber) – gemessen wird,
/// welcher Anteil gefunden wird (ein Tippfehler ab 6 Zeichen erlaubt).
const _expectedText = <String, List<String>>{
  'stempel_violett': ['Beispiel', 'Musterstr', '12345', '01234'],
  'stempel_blau': ['Beispiel', 'Musterstr', '12345', '01234'],
  'stempel_rot_rund': ['Beispiel', 'Musterstr', '12345', '01234', 'KINDERARZT'],
  'stempel_blau_photo': ['Beispiel', 'Musterstr', '12345', '01234'],
  'stempel_rot_rund_photo': ['Beispiel', 'Musterstr', '12345', '01234', 'KINDERARZT'],
  'aufkleber': ['Infanrix', 'A21CB234A', '14.04.2026', 'Rotarix', 'AROLC321AA', 'Beispiel'],
  'aufkleber_photo': ['Infanrix', 'A21CB234A', '14.04.2026', 'Rotarix', 'AROLC321AA', 'Beispiel'],
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('OCR-Messung', (tester) async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'ocr_bench'));
    final out = Directory(p.join(dir.path, 'out'))..createSync(recursive: true);
    final files = dir.listSync().whereType<File>().where((f) => RegExp(r'\.(png|jpe?g)$').hasMatch(f.path)).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    expect(files, isNotEmpty, reason: 'Keine Bilder in ${dir.path}');

    const recognizer = PlatformTextRecognizer();
    const tools = PageImageTools();
    var typeOk = 0;
    var examOk = 0;
    var valuesOk = 0;
    var valuesTotal = 0;
    var termsFound = 0;
    var termsTotal = 0;
    final report = StringBuffer('datei\tzeit\tunters.\tabschnitt\tconf\tgewicht\tlänge\tkopf\n');
    for (final f in files) {
      final name = p.basenameWithoutExtension(f.path);
      final watch = Stopwatch()..start();
      // Wie in der App: aufbereiten, automatisch erkannte Seite entzerren, erkennen.
      final ocr = await tester.runAsync(() async {
        final prepared = await tools.prepare(f.path);
        final corners = prepared.corners;
        final path = corners == null ? prepared.path : await tools.warp(prepared.path, corners);
        return await recognizer.recognize(path);
      });
      watch.stop();
      final type = const PageClassifier().classify(ocr!);
      final x = const PageExtractor().extract(type, ocr, today: DateTime(2026, 10));
      File(p.join(out.path, '$name.json')).writeAsStringSync(
        const JsonEncoder.withIndent(' ').convert([
          for (final l in ocr.lines)
            {'text': l.text, 'l': l.box?.left, 't': l.box?.top, 'r': l.box?.right, 'b': l.box?.bottom},
        ]),
      );
      var terms = '';
      final wanted = _expectedText[name];
      if (wanted != null) {
        final folded = foldOcr(ocr.text);
        final found = wanted.where((t) {
          final f = foldOcr(t);
          return containsApprox(folded, f, f.length >= 6 ? 1 : 0);
        }).toList();
        termsFound += found.length;
        termsTotal += wanted.length;
        terms = '\tBegriffe ${found.length}/${wanted.length}';
      }
      final exp = _expected[name];
      String mark(bool ok) => ok ? '✓' : '✗';
      if (exp != null) {
        final examHit = exp.$1 == type.examId;
        final sectionHit = exp.$2 == type.section;
        if (examHit) examOk++;
        if (sectionHit) typeOk++;
        final vals = [(exp.$3, x.weightG?.value), (exp.$4, x.lengthMm?.value), (exp.$5, x.headMm?.value)];
        for (final (want, got) in vals) {
          if (want == null) continue;
          valuesTotal++;
          if (want == got) valuesOk++;
        }
        report.writeln(
          '$name\t${watch.elapsedMilliseconds}ms\t${type.examId}${mark(examHit)}\t${type.section.name}${mark(sectionHit)}'
          '\t${type.confidence}\t${x.weightG?.value}\t${x.lengthMm?.value}\t${x.headMm?.value}$terms',
        );
      } else {
        report.writeln(
          '$name\t${watch.elapsedMilliseconds}ms\t${type.examId}\t${type.section.name}\t${type.confidence}',
        );
      }
    }
    final n = files.where((f) => _expected.containsKey(p.basenameWithoutExtension(f.path))).length;
    report.writeln(
      'Untersuchung: $examOk/$n · Abschnitt: $typeOk/$n · Körpermaße: $valuesOk/$valuesTotal · Begriffe: $termsFound/$termsTotal',
    );
    File(p.join(out.path, 'report.tsv')).writeAsStringSync(report.toString());
    // Ausgabe für die Konsole – der Bericht liegt zusätzlich als Datei vor.
    // ignore: avoid_print
    print('OCR-BENCH\n$report');
  });
}
