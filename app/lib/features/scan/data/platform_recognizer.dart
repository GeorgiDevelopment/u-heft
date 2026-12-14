import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uheft/features/scan/domain/box_rect.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';

const _channel = MethodChannel('de.georgidevelopment.uheft/ocr');

/// Native Texterkennung: Apple Vision (iOS) bzw. PaddleOCR über ONNX Runtime (Android).
/// Beide laufen vollständig auf dem Gerät – keine Cloud, keine Google-Dienste.
class PlatformTextRecognizer implements TextRecognizerService {
  const new();

  @override
  Future<OcrResult> recognize(String imagePath) async {
    // iOS liefert eine Liste von Zeilen, Android Zeilen und Wörter.
    final raw = await _channel.invokeMethod<Object?>('recognize', {'path': imagePath});
    List<OcrLine> parse(Object? list, {bool? rotated}) => [
      for (final l in (list as List<Object?>? ?? const []).cast<Map<Object?, Object?>>())
        if (rotated == null || (l['rotated'] == true) == rotated)
          OcrLine(l['text']! as String, BoxRect.fromLTRB(_n(l['left']), _n(l['top']), _n(l['right']), _n(l['bottom']))),
    ];
    // Gedrehte Zeilen (Stempel, schräge Etiketten) haben keine Wörter und bleiben, wie sie sind;
    // sonst würden Wörter anderer Zeilen aus ihrem umschließenden Rechteck einsortiert.
    final lines =
        (raw is Map
              ? [
                  ...splitLinesAtGaps(parse(raw['lines'], rotated: false), parse(raw['words'])),
                  ...parse(raw['lines'], rotated: true),
                ]
              : parse(raw))
          ..sort((a, b) {
            final dy = a.box!.top - b.box!.top;
            return dy.abs() < a.box!.height * 0.5 ? a.box!.left.compareTo(b.box!.left) : dy.sign.toInt();
          });
    return OcrResult(lines);
  }

  static double _n(Object? v) => (v! as num).toDouble();
}

final textRecognizerProvider = Provider<TextRecognizerService>((ref) => const PlatformTextRecognizer());

final documentCaptureProvider = Provider<DocumentCapture>((ref) => const DocumentCapture());

final pageImageToolsProvider = Provider<PageImageTools>((ref) => const PageImageTools());

/// Seiten aufnehmen, ohne Cloud- oder Google-Dienste:
/// iOS nutzt Apples Dokumentenkamera (Kantenerkennung, Entzerrung),
/// Android und der Simulator die System-Kamera bzw. Fotoauswahl.
class DocumentCapture {
  const new();

  /// Liefert die Dokumentenkamera bereits zugeschnittene Seiten (iOS)?
  /// Sonst folgt nach der Aufnahme der Zuschnitt in der App.
  bool get cropsPages => Platform.isIOS;

  Future<List<String>> camera() async {
    if (Platform.isIOS) {
      try {
        final paths = await _channel.invokeListMethod<String>('scanDocument');
        return paths ?? const [];
      } on PlatformException catch (e) {
        if (e.code != 'unsupported') rethrow;
        // Simulator: keine Dokumentenkamera – auf Fotoauswahl ausweichen.
        return await gallery();
      }
    }
    final photo = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 90);
    return photo == null ? const [] : [photo.path];
  }

  Future<List<String>> gallery() async {
    final picked = await ImagePicker().pickMultiImage(imageQuality: 90);
    return picked.map((x) => x.path).toList();
  }

  /// Android kann die App beenden, während die Kamera offen ist – das Foto
  /// liegt dann beim nächsten Start bereit.
  Future<List<String>> lostPhotos() async {
    if (!Platform.isAndroid) return const [];
    final lost = await ImagePicker().retrieveLostData();
    return [...?lost.files?.map((x) => x.path)];
  }
}

/// Ein aufrecht gedrehtes, verkleinertes Foto mit vorgeschlagenen Seitenecken.
class PreparedImage {
  const new({required this.path, required this.size, this.corners});

  final String path;
  final Size size;

  /// Oben links, oben rechts, unten rechts, unten links – oder `null`, wenn
  /// keine Seite zu erkennen war.
  final List<Offset>? corners;
}

/// Zuschnitt und Entzerrung (nur Android, nativ ohne OpenCV).
class PageImageTools {
  const new();

  Future<PreparedImage> prepare(String path) async {
    final raw = (await _channel.invokeMapMethod<String, Object?>('prepare', {'path': path}))!;
    final c = (raw['corners'] as List<Object?>?)?.cast<num>();
    return PreparedImage(
      path: raw['path']! as String,
      size: Size((raw['width']! as num).toDouble(), (raw['height']! as num).toDouble()),
      corners: c == null ? null : [for (var i = 0; i < 8; i += 2) Offset(c[i].toDouble(), c[i + 1].toDouble())],
    );
  }

  /// Schneidet das Viereck aus und entzerrt es; liefert den Pfad des neuen Bilds.
  Future<String> warp(String path, List<Offset> corners) async => (await _channel.invokeMethod<String>('warp', {
    'path': path,
    'corners': [
      for (final c in corners) ...[c.dx, c.dy],
    ],
  }))!;
}
