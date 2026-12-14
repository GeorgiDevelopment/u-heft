import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Speichert Screenshots aus `integration_test/store_screenshots_test.dart`
/// nach `$SHOT_DIR` (Standard: build/screenshots).
Future<void> main() => integrationDriver(
  onScreenshot: (name, bytes, [args]) async {
    final dir = Directory(Platform.environment['SHOT_DIR'] ?? 'build/screenshots')..createSync(recursive: true);
    File('${dir.path}/$name.png').writeAsBytesSync(bytes);
    return true;
  },
);
