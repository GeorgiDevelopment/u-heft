// Store-Texte für Google Play und App Store aus einer Quelle.
//
// Quelle sind die Play-Texte unter fastlane/metadata/android/de-DE. Daraus
// werden die gleichlautenden App-Store-Felder erzeugt (Name, Beschreibung ohne
// HTML und mit den Abweichungen aus _iosReplacements, Versionshinweise der aktuellen Version, Datenschutz-URL aus brand.dart).
// Nur im App Store gibt es Untertitel, Schlüsselwörter, Werbetext und
// Support-URL – die liegen direkt unter fastlane/metadata/ios/de-DE.
// Geprüft werden auch die Screenshots (tool/store_screenshots.sh): gleiche
// Anzahl wie Bildunterschriften, Pixelgrößen der Stores, kein Alphakanal.
//
//   dart run tool/store_metadata.dart           App-Store-Felder neu schreiben
//   dart run tool/store_metadata.dart --check   nur prüfen (CI), Exit-Code 1 bei Abweichung
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max, min;
import 'dart:typed_data';

const _locale = 'de-DE';
const _android = 'fastlane/metadata/android/$_locale';
const _ios = 'fastlane/metadata/ios/$_locale';

/// Längengrenzen der Stores (Zeichen).
const _limits = {
  '$_android/title.txt': 30,
  '$_android/short_description.txt': 80,
  '$_android/full_description.txt': 4000,
  '$_ios/name.txt': 30,
  '$_ios/subtitle.txt': 30,
  '$_ios/keywords.txt': 100,
  '$_ios/promotional_text.txt': 170,
  '$_ios/description.txt': 4000,
  '$_ios/release_notes.txt': 4000,
};

/// Play erlaubt in der Beschreibung nur wenige Tags, der App Store gar keine.
final _allowedPlayTags = RegExp(r'</?(b|i|u|br)\s*/?>');

void main(List<String> args) {
  Directory.current = File.fromUri(Platform.script).parent.parent;
  final check = args.contains('--check');
  final errors = <String>[];

  final (versionName, versionCode) = _pubspecVersion();
  final changelog = File('$_android/changelogs/$versionCode.txt');
  if (!changelog.existsSync()) {
    errors.add('Versionshinweise fehlen: ${changelog.path} (pubspec: $versionName+$versionCode)');
  } else if (_length(changelog.readAsStringSync()) > 500) {
    errors.add('${changelog.path}: länger als 500 Zeichen (Grenze bei Google Play)');
  }

  final description = _read('$_android/full_description.txt');
  final unknownTags = RegExp('<[^>]+>').allMatches(description).map((m) => m[0]!).where((t) {
    return !_allowedPlayTags.hasMatch(t);
  });
  if (unknownTags.isNotEmpty) errors.add('full_description.txt: nicht erlaubte Tags ${unknownTags.toSet()}');

  final generated = {
    '$_ios/name.txt': '${_read('$_android/title.txt').trim()}\n',
    '$_ios/description.txt': '${_iosDescription(description, errors).trim()}\n',
    if (changelog.existsSync()) '$_ios/release_notes.txt': '${changelog.readAsStringSync().trim()}\n',
    '$_ios/privacy_url.txt': '${_brandConstant('privacyUrl')}\n',
  };

  for (final MapEntry(key: path, value: content) in generated.entries) {
    final file = File(path);
    final current = file.existsSync() ? file.readAsStringSync() : null;
    if (current == content) continue;
    if (check) {
      errors.add('$path weicht von der Quelle ab – `dart run tool/store_metadata.dart` ausführen');
    } else {
      file.writeAsStringSync(content);
      stdout.writeln('geschrieben: $path');
    }
  }

  for (final MapEntry(key: path, value: max) in _limits.entries) {
    final file = File(path);
    if (!file.existsSync()) {
      // Fehlende erzeugte Dateien meldet schon der Vergleich oben.
      if (generated.containsKey(path)) continue;
      errors.add('$path fehlt');
      continue;
    }
    final length = _length(file.readAsStringSync());
    if (length == 0) errors.add('$path ist leer');
    if (length > max) errors.add('$path: $length Zeichen, erlaubt sind $max');
  }

  for (final url in ['$_ios/privacy_url.txt', '$_ios/support_url.txt']) {
    final file = File(url);
    if (file.existsSync() && !file.readAsStringSync().trim().startsWith('https://')) {
      errors.add('$url: muss eine https-URL sein');
    }
  }

  errors.addAll(_checkScreenshots());

  if (errors.isNotEmpty) {
    stderr.writeln(errors.map((e) => '✗ $e').join('\n'));
    exit(1);
  }
  stdout.writeln('✓ Store-Texte und Screenshots vollständig, für beide Stores gleich ($versionName+$versionCode)');
}

String _read(String path) => File(path).readAsStringSync();

/// Zeichen wie die Stores sie zählen (Unicode-Zeichen, ohne Zeilenende am Schluss).
int _length(String s) => s.trimRight().runes.length;

/// Bewusste Abweichungen der App-Store-Beschreibung: kein Bezug auf Android, Apples Namen für die Entsperrung.
const _iosReplacements = {
  '• iPhone und Android lassen sich mischen\n': '',
  '• Optional mit Fingerabdruck oder Gerätecode gesperrt': '• Optional mit Face ID, Touch ID oder Gerätecode gesperrt',
};

String _iosDescription(String description, List<String> errors) {
  var text = _stripTags(description);
  for (final MapEntry(key: from, value: to) in _iosReplacements.entries) {
    if (!text.contains(from)) errors.add('full_description.txt: Text für die iOS-Ersetzung fehlt: ${from.trim()}');
    text = text.replaceAll(from, to);
  }
  if (text.contains('Android')) errors.add('iOS-Beschreibung nennt Android');
  return text;
}

String _stripTags(String s) => s.replaceAll(_allowedPlayTags, '');

(String, int) _pubspecVersion() {
  final match = RegExp(r'^version:\s*([\d.]+)\+(\d+)\s*$', multiLine: true).firstMatch(_read('pubspec.yaml'));
  if (match == null) throw StateError('pubspec.yaml: version <name>+<code> nicht gefunden');
  return (match[1]!, int.parse(match[2]!));
}

String _brandConstant(String name) {
  final match = RegExp("static const $name = '([^']+)';").firstMatch(_read('lib/core/brand/brand.dart'));
  if (match == null) throw StateError('brand.dart: $name nicht gefunden');
  return match[1]!;
}

/// Screenshots: je Store und Gerät so viele wie Bildunterschriften, in den
/// geforderten Größen und ohne Transparenz.
List<String> _checkScreenshots() {
  final errors = <String>[];
  final captions = (jsonDecode(_read('fastlane/metadata/screenshots.$_locale.json')) as List).length;
  void check(String dir, RegExp name, bool Function(int w, int h) sizeOk, String sizeHint) {
    final files = Directory(dir).existsSync()
        ? (Directory(dir).listSync().whereType<File>().where((f) => name.hasMatch(f.uri.pathSegments.last)).toList())
        : <File>[];
    if (files.length != captions) {
      errors.add('$dir (${name.pattern}): ${files.length} Screenshots, erwartet $captions – tool/store_screenshots.sh');
    }
    for (final f in files) {
      final (w, h, alpha) = _png(f);
      if (!sizeOk(w, h)) errors.add('${f.path}: $w×$h, erwartet $sizeHint');
      if (alpha) errors.add('${f.path}: hat einen Alphakanal');
    }
  }

  check(
    '$_android/images/phoneScreenshots',
    RegExp(r'^\d+_de-DE\.png$'),
    (w, h) => min(w, h) >= 320 && max(w, h) <= 3840 && max(w, h) <= 2 * min(w, h),
    '320–3840 px, höchstens 2:1',
  );
  check(
    'fastlane/screenshots/ios/$_locale',
    RegExp(r'^\d+_iphone69\.png$'),
    (w, h) => w == 1320 && h == 2868,
    '1320×2868',
  );
  check(
    'fastlane/screenshots/ios/$_locale',
    RegExp(r'^\d+_ipad13\.png$'),
    (w, h) => w == 2064 && h == 2752,
    '2064×2752',
  );
  return errors;
}

/// Breite, Höhe und Alphakanal aus dem PNG-Kopf (IHDR).
(int, int, bool) _png(File file) {
  final head = file.openSync()..setPositionSync(0);
  final bytes = head.readSync(26);
  head.closeSync();
  final data = ByteData.sublistView(bytes);
  final colorType = bytes[25];
  return (data.getUint32(16), data.getUint32(20), colorType == 4 || colorType == 6);
}
