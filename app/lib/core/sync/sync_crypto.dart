import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:meta/meta.dart';

/// Kopplung zweier Handys für den Familien-Sync.
///
/// Der QR-Code trägt ein Einmal-Geheimnis (PSK für Noise XXpsk3), den Fingerabdruck des statischen Schlüssels des
/// zeigenden Handys und seine Adressen im lokalen Netz – nie Daten oder Datenschlüssel.

final _rng = Random.secure();

Uint8List randomBytes(int n) => Uint8List.fromList(List.generate(n, (_) => _rng.nextInt(256)));

/// Kurzer Fingerabdruck eines öffentlichen Schlüssels (16 Byte SHA-256).
Future<List<int>> fingerprint(List<int> publicKey) async => (await Sha256().hash(publicKey)).bytes.sublist(0, 16);

bool sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

/// Inhalt des QR-Codes: `uheft-pair:2:<Geheimnis>:<Fingerabdruck>:<Host:Port,…>` (Base64url ohne Auffüllung).
@immutable
class PairingInvite {
  const new({required this.secret, required this.fingerprint, required this.addresses});

  factory parse(String text) {
    final parts = text.trim().split(':');
    // Adressen enthalten selbst Doppelpunkte (Port, IPv6) – alles ab Teil 4 gehört dazu.
    if (parts.length < 5 || parts[0] != 'uheft-pair' || parts[1] != '2') {
      throw const FormatException('Kein U-Heft-Kopplungscode');
    }
    List<int> b64(String s) => base64Url.decode(base64Url.normalize(s));
    final secret = b64(parts[2]);
    final fp = b64(parts[3]);
    final addresses = [
      for (final a in parts.sublist(4).join(':').split(','))
        if (a.isNotEmpty) PeerAddress.parse(a),
    ];
    if (secret.length != 32 || fp.length != 16 || addresses.isEmpty) {
      throw const FormatException('Kopplungscode unvollständig');
    }
    return PairingInvite(secret: secret, fingerprint: fp, addresses: addresses);
  }

  /// PSK für Noise XXpsk3 (32 Byte).
  final List<int> secret;

  /// Fingerabdruck des statischen Schlüssels des zeigenden Handys – passt der Schlüssel im Handshake nicht dazu,
  /// bricht das scannende Handy ab.
  final List<int> fingerprint;
  final List<PeerAddress> addresses;

  static List<int> newSecret() => randomBytes(32);

  String encode() {
    String b64(List<int> b) => base64Url.encode(b).replaceAll('=', '');
    return 'uheft-pair:2:${b64(secret)}:${b64(fingerprint)}:${addresses.join(',')}';
  }
}

/// Adresse im lokalen Netz.
@immutable
class PeerAddress {
  const new(this.host, this.port);

  factory parse(String text) {
    final i = text.lastIndexOf(':');
    final port = i < 0 ? null : int.tryParse(text.substring(i + 1));
    if (port == null || port <= 0 || port > 65535) throw const FormatException('Adresse ohne Port');
    var host = text.substring(0, i);
    if (host.startsWith('[') && host.endsWith(']')) host = host.substring(1, host.length - 1);
    return PeerAddress(host, port);
  }

  final String host;
  final int port;

  @override
  String toString() => host.contains(':') ? '[$host]:$port' : '$host:$port';

  @override
  bool operator ==(Object other) => other is PeerAddress && other.host == host && other.port == port;

  @override
  int get hashCode => Object.hash(host, port);
}
