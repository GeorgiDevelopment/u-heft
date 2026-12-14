import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Schlüssel und Chunk-Verschlüsselung für Sicherungsdateien („UHB1“).
///
/// - Schlüssel: HKDF-SHA256 aus den 120 Bit des Wiederherstellungscodes und
///   einem zufälligen Salt je Datei.
/// - Chunks: AES-256-GCM; die Nonce ergibt sich aus Eintrag, Chunk-Nummer und
///   „letzter Chunk“ (STREAM-Konstruktion). Vertauschte, fehlende oder
///   abgeschnittene Chunks schlagen bei der Authentifizierung fehl. Weil jede
///   Datei einen eigenen Schlüssel hat (Salt), wiederholt sich keine Nonce.
/// - Zusätzlich authentifiziert: der SHA-256 des Klartext-Headers.
class BackupCipher {
  new _(this._key, this._aad);

  static final _info = utf8.encode('uheft-backup-v1/aes-256-gcm');
  static final _aes = AesGcm.with256bits();
  static const macLength = 16;

  final SecretKey _key;
  final List<int> _aad;

  static Future<BackupCipher> derive({
    required List<int> code,
    required List<int> salt,
    required List<int> header,
  }) async {
    final key = await Hkdf(
      hmac: Hmac.sha256(),
      outputLength: 32,
    ).deriveKey(secretKey: SecretKey(code), nonce: salt, info: _info);
    final aad = (await Sha256().hash(header)).bytes;
    return BackupCipher._(key, aad);
  }

  /// Liefert Chiffretext und MAC (16 Byte angehängt).
  Future<Uint8List> seal(List<int> clear, {required int entry, required int chunk, required bool last}) async {
    final box = await _aes.encrypt(clear, secretKey: _key, nonce: _nonce(entry, chunk, last), aad: _aad);
    return Uint8List(box.cipherText.length + macLength)
      ..setAll(0, box.cipherText)
      ..setAll(box.cipherText.length, box.mac.bytes);
  }

  /// Wirft [SecretBoxAuthenticationError], wenn Schlüssel oder Daten nicht passen.
  Future<List<int>> open(Uint8List sealed, {required int entry, required int chunk, required bool last}) {
    final split = sealed.length - macLength;
    final box = SecretBox(
      Uint8List.sublistView(sealed, 0, split),
      nonce: _nonce(entry, chunk, last),
      mac: Mac(Uint8List.sublistView(sealed, split)),
    );
    return _aes.decrypt(box, secretKey: _key, aad: _aad);
  }

  static List<int> _nonce(int entry, int chunk, bool last) {
    final data = ByteData(12)
      ..setUint32(0, entry)
      ..setUint32(4, chunk)
      ..setUint32(8, last ? 1 : 0);
    return data.buffer.asUint8List();
  }
}
