import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Liest den Kopplungscode per Foto: Systemkamera, dann Erkennung auf dem Gerät (Vision bzw. ZXing) über den
/// Bildanalyse-Kanal – keine Cloud, keine Google-Dienste.
class QrReader {
  const new();

  static const _channel = MethodChannel('de.georgidevelopment.uheft/ocr');

  /// `null`, wenn abgebrochen; leerer Text, wenn im Foto kein QR-Code zu finden war. [fromGallery] nur in
  /// Debug-Builds (Simulatoren haben keine Kamera).
  Future<String?> scan({bool fromGallery = false}) async {
    final source = fromGallery && kDebugMode ? ImageSource.gallery : ImageSource.camera;
    final photo = await ImagePicker().pickImage(source: source, imageQuality: 90);
    if (photo == null) return null;
    try {
      final text = await _channel.invokeMethod<String>('decodeQr', {'path': photo.path});
      return text ?? '';
    } finally {
      // Das Foto wird nur für den Code gebraucht (bei der Galerie ist es eine Kopie der Bildauswahl).
      await File(photo.path).delete().catchError((_) => File(photo.path));
    }
  }
}

final qrReaderProvider = Provider<QrReader>((ref) => const QrReader());
