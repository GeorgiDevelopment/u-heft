import 'dart:io';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Teilt eine PDF über den Teilen-Dialog des Systems und löscht die Zwischendatei danach sofort.
///
/// Statt `Printing.sharePdf`: Das Druck-Plugin gibt unter Android allen Apps, die Teilen annehmen, Lese- und
/// Schreibrecht auf die Datei (Sicherheitsaudit B8). `share_plus` gibt nur dem gewählten Ziel Leserecht; seine Kopie in
/// `cache/share_plus/` räumt `cleanTemp` beim nächsten Start weg.
Future<void> sharePdf(Uint8List bytes, String fileName, {required BuildContext context}) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  // Fester Ordner: Bleibt nach einem Absturz etwas liegen, löscht `cleanTemp` es beim nächsten Start sofort.
  final dir = Directory(p.join((await getTemporaryDirectory()).path, 'share_pdf'));
  await dir.create(recursive: true);
  try {
    final file = File(p.join(dir.path, safePdfName(fileName)));
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        sharePositionOrigin: origin,
      ),
    );
  } finally {
    if (dir.existsSync()) await dir.delete(recursive: true);
  }
}

/// Dateiname ohne Pfadanteile oder Sonderzeichen (der Vorname kommt aus der Eingabe der Eltern).
@visibleForTesting
String safePdfName(String fileName) {
  final stem = fileName.endsWith('.pdf') ? fileName.substring(0, fileName.length - 4) : fileName;
  final base = stem.replaceAll(RegExp('[^0-9A-Za-zÄÖÜäöüß_-]+'), '_');
  return '${base.replaceAll('_', '').isEmpty ? 'U-Heft' : base}.pdf';
}
