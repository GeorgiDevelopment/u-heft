import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/features/scan/presentation/scan_screen.dart';

void main() {
  test('verweigerter Zugriff nennt den Weg über die Systemeinstellungen', () {
    for (final code in ['camera_access_denied', 'photo_access_denied']) {
      expect(captureErrorMessage(PlatformException(code: code)), contains('Systemeinstellungen'));
    }
  });

  test('andere Fehler: allgemeine Meldung mit nächstem Schritt', () {
    expect(captureErrorMessage(StateError('x')), contains('noch einmal'));
  });
}
