import 'dart:math';
import 'dart:typed_data';

import 'package:meta/meta.dart';

/// Wiederherstellungscode für Sicherungen: 120 Zufallsbit, als 24 Zeichen
/// Crockford-Base32 in Sechsergruppen zu vier Zeichen (`ABCD-EFGH-…`).
///
/// Volle Entropie – deshalb reicht HKDF zur Schlüsselableitung (kein
/// langsames Passwort-Hashing nötig). Beim Abtippen sind Verwechsler erlaubt:
/// O → 0, I/L → 1, Klein-/Großschreibung, Leerzeichen und Striche.
@immutable
class RecoveryCode {
  const new _(this.bytes);

  factory generate([Random? random]) {
    final rnd = random ?? Random.secure();
    return RecoveryCode._(Uint8List.fromList(List.generate(byteLength, (_) => rnd.nextInt(256))));
  }

  /// Wirft [FormatException] bei falscher Länge oder unbekannten Zeichen.
  factory parse(String input) {
    final normalized = input
        .toUpperCase()
        .replaceAll(RegExp(r'[\s\-–]'), '')
        .replaceAll('O', '0')
        .replaceAll(RegExp('[IL]'), '1');
    if (normalized.length != length) {
      throw FormatException('Der Code hat $length Zeichen (eingegeben: ${normalized.length}).');
    }
    var bits = BigInt.zero;
    for (final char in normalized.split('')) {
      final value = _alphabet.indexOf(char);
      if (value < 0) throw FormatException('Unbekanntes Zeichen „$char“ im Code.');
      bits = (bits << 5) | BigInt.from(value);
    }
    final bytes = Uint8List(byteLength);
    for (var i = byteLength - 1; i >= 0; i--) {
      bytes[i] = (bits & BigInt.from(0xff)).toInt();
      bits >>= 8;
    }
    return RecoveryCode._(bytes);
  }

  static RecoveryCode? tryParse(String input) {
    try {
      return RecoveryCode.parse(input);
    } on FormatException {
      return null;
    }
  }

  static const byteLength = 15;
  static const length = 24;
  static const _alphabet = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';

  final Uint8List bytes;

  /// 24 Zeichen ohne Trennzeichen.
  String get compact {
    var bits = BigInt.zero;
    for (final b in bytes) {
      bits = (bits << 8) | BigInt.from(b);
    }
    final chars = List.filled(length, '');
    for (var i = length - 1; i >= 0; i--) {
      chars[i] = _alphabet[(bits & BigInt.from(31)).toInt()];
      bits >>= 5;
    }
    return chars.join();
  }

  /// Zum Anzeigen und Ausdrucken: `ABCD-EFGH-JKMN-PQRS-TVWX-YZ01`.
  String get display => [for (var i = 0; i < length; i += 4) compact.substring(i, i + 4)].join('-');

  List<String> get groups => display.split('-');

  @override
  bool operator ==(Object other) => other is RecoveryCode && other.compact == compact;

  @override
  int get hashCode => compact.hashCode;

  @override
  String toString() => 'RecoveryCode(****)';
}
