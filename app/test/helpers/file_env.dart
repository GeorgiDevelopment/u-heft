import 'dart:io';

import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/security/key_store.dart';

/// Pfade eines „Geräts“ in einem Temp-Verzeichnis.
AppPaths devicePaths(Directory root, String name) => AppPaths(
  Directory('${root.path}/$name/support')..createSync(recursive: true),
  Directory('${root.path}/$name/tmp')..createSync(recursive: true),
);

/// Öffnet die verschlüsselten Daten wie beim App-Start (ohne Hintergrund-Isolate).
Future<AppEnvironment> openDevice(AppPaths paths) => Bootstrap(paths, KeyStore(), inBackground: false).open();
