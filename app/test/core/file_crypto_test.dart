import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/security/file_crypto.dart';

void main() {
  test('Scans werden verschlüsselt gespeichert und wieder gelesen', () async {
    final dir = Directory.systemTemp.createTempSync('uheft_files');
    addTearDown(() => dir.deleteSync(recursive: true));
    final crypto = FileCrypto(Uint8List.fromList(List.filled(32, 7)), dir);
    final plain = Uint8List.fromList('Körpergewicht 3280 g'.codeUnits);

    final stored = await crypto.store(plain, 'scan.uhf');
    final raw = File('${dir.path}/scan.uhf').readAsBytesSync();
    expect(String.fromCharCodes(raw).contains('3280'), isFalse);
    expect(await crypto.load(stored.fileName), plain);
    expect(stored.sha256.length, 64);

    final other = FileCrypto(Uint8List.fromList(List.filled(32, 8)), dir);
    await expectLater(other.load('scan.uhf'), throwsA(anything));
  });

  test('Dateinamen mit Pfadanteil werden abgewiesen und nie außerhalb gelöscht', () async {
    final root = Directory.systemTemp.createTempSync('uheft_root');
    addTearDown(() => root.deleteSync(recursive: true));
    final scans = Directory('${root.path}/scans')..createSync();
    final db = File('${root.path}/uheft.sqlite')..writeAsStringSync('db');
    final crypto = FileCrypto(Uint8List.fromList(List.filled(32, 7)), scans);

    for (final name in ['../uheft.sqlite', db.path, 'a/b.uhf', '..', 'scan.uhf/../x.uhf']) {
      expect(FileCrypto.isValidName(name), isFalse, reason: name);
      await crypto.delete(name);
      expect(crypto.contains(name), isFalse);
      await expectLater(crypto.load(name), throwsArgumentError);
      await expectLater(crypto.store(Uint8List(1), name), throwsArgumentError);
    }
    expect(db.existsSync(), isTrue);
  });
}
