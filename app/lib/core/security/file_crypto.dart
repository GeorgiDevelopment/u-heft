import 'dart:io';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;

/// Verschlüsselt Scan-Bilder mit AES-256-GCM.
/// Dateiformat: `UHF1` | Nonce (12 Byte) | Ciphertext | MAC (16 Byte).
class FileCrypto {
  new(Uint8List key, this.directory) : _key = SecretKey(key);

  final SecretKey _key;
  final Directory directory;
  final _algorithm = AesGcm.with256bits();

  static final _magic = Uint8List.fromList('UHF1'.codeUnits);

  static final _validName = RegExp(r'^[0-9A-Za-z_-]{1,80}\.uhf$');

  /// Gültiger Scan-Dateiname: nur ein Name im Scan-Ordner, kein Pfad. Dateinamen können aus dem Familien-Sync oder einer
  /// Sicherung stammen – ohne diese Prüfung könnten `..` oder ein absoluter Pfad Dateien außerhalb treffen.
  static bool isValidName(String fileName) => _validName.hasMatch(fileName);

  File _file(String fileName) {
    if (!isValidName(fileName)) throw ArgumentError.value(fileName, 'fileName', 'Kein gültiger Scan-Dateiname');
    return File(p.join(directory.path, fileName));
  }

  /// Speichert [plain] verschlüsselt und liefert Dateiname und SHA-256 des Klartexts.
  Future<({String fileName, String sha256})> store(Uint8List plain, String fileName) async {
    final box = await _algorithm.encrypt(plain, secretKey: _key);
    final out = BytesBuilder(copy: false)
      ..add(_magic)
      ..add(box.nonce)
      ..add(box.cipherText)
      ..add(box.mac.bytes);
    await directory.create(recursive: true);
    await _file(fileName).writeAsBytes(out.takeBytes(), flush: true);
    final hash = await Sha256().hash(plain);
    return (fileName: fileName, sha256: hash.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join());
  }

  Future<Uint8List> load(String fileName) async {
    final bytes = await _file(fileName).readAsBytes();
    return await decrypt(bytes);
  }

  Future<Uint8List> decrypt(Uint8List bytes) async {
    if (bytes.length < 4 + 12 + 16 || !_startsWithMagic(bytes)) {
      throw const FormatException('Keine verschlüsselte U-Heft-Datei');
    }
    final nonce = bytes.sublist(4, 16);
    final mac = Mac(bytes.sublist(bytes.length - 16));
    final cipher = bytes.sublist(16, bytes.length - 16);
    final plain = await _algorithm.decrypt(
      SecretBox(cipher, nonce: nonce, mac: mac),
      secretKey: _key,
    );
    return Uint8List.fromList(plain);
  }

  /// Liegt die Datei hier? (Beim Familien-Sync kommen Scans nach dem Datensatz.)
  bool contains(String fileName) => isValidName(fileName) && _file(fileName).existsSync();

  /// Löscht den Scan; ungültige Namen werden übergangen (nie außerhalb des Scan-Ordners löschen).
  Future<void> delete(String fileName) async {
    if (!isValidName(fileName)) return;
    final f = _file(fileName);
    if (f.existsSync()) await f.delete();
  }

  static bool _startsWithMagic(Uint8List b) {
    for (var i = 0; i < _magic.length; i++) {
      if (b[i] != _magic[i]) return false;
    }
    return true;
  }
}
