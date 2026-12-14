import 'package:uheft/features/scan/domain/box_rect.dart';

/// Eine erkannte Textzeile, optional mit Position im Bild.
class OcrLine {
  const new(this.text, [this.box]);

  final String text;
  final BoxRect? box;

  @override
  String toString() => 'OcrLine($text, $box)';
}

class OcrResult {
  const new(this.lines);

  /// Für Tests und Text ohne Positionsangaben.
  factory fromText(String text) => OcrResult([
    for (final l in text.split('\n'))
      if (l.trim().isNotEmpty) OcrLine(l.trim()),
  ]);

  final List<OcrLine> lines;

  String get text => lines.map((l) => l.text).join('\n');

  bool get hasGeometry => lines.isNotEmpty && lines.every((l) => l.box != null);
}

/// Abstrakte Texterkennung – im MVP Google ML Kit, vollständig auf dem Gerät.
abstract interface class TextRecognizerService {
  Future<OcrResult> recognize(String imagePath);
}

/// Trennt Zeilen dort auf, wo zwischen zwei Wörtern eine Lücke größer als
/// [gapFactor] × Schrifthöhe liegt – also an den Spaltengrenzen des Hefts
/// („Körpergewicht in g“ | „Körperlänge in cm“ | „Kopfumfang in cm“).
/// Wörter werden der Zeile zugeordnet, in der ihr Mittelpunkt liegt.
List<OcrLine> splitLinesAtGaps(List<OcrLine> lines, List<OcrLine> words, {double gapFactor = 1.0}) {
  final result = <OcrLine>[];
  final used = <OcrLine>{};
  for (final line in lines) {
    final box = line.box;
    if (box == null) {
      result.add(line);
      continue;
    }
    final inLine = words.where((w) => w.box != null && !used.contains(w) && box.contains(w.box!.center)).toList()
      ..sort((a, b) => a.box!.left.compareTo(b.box!.left));
    if (inLine.length < 2) {
      result.add(line);
      continue;
    }
    used.addAll(inLine);
    final heights = inLine.map((w) => w.box!.height).toList()..sort();
    final median = heights[heights.length ~/ 2];
    var group = <OcrLine>[inLine.first];
    void flush() {
      final union = group.map((w) => w.box!).reduce((a, b) => a.expandToInclude(b));
      result.add(OcrLine(group.map((w) => w.text).join(' '), union));
    }

    for (final w in inLine.skip(1)) {
      final gap = w.box!.left - group.last.box!.right;
      if (gap > median * gapFactor) {
        flush();
        group = [w];
      } else {
        group.add(w);
      }
    }
    flush();
  }
  return result;
}
