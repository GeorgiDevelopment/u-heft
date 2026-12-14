import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/backup/recovery_code.dart';

void main() {
  test('Hin und zurück: 24 Zeichen in Sechsergruppen', () {
    final code = RecoveryCode.generate(Random(1));
    expect(code.compact, hasLength(24));
    expect(code.display, matches(RegExp(r'^([0-9A-HJKMNP-TV-Z]{4}-){5}[0-9A-HJKMNP-TV-Z]{4}$')));
    expect(RecoveryCode.parse(code.display), code);
    expect(RecoveryCode.parse(code.compact).bytes, code.bytes);
  });

  test('Verwechsler, Kleinschreibung, Leerzeichen und Striche werden toleriert', () {
    final code = RecoveryCode.parse('0123-4567-89AB-CDEF-GHJK-MNPQ');
    expect(RecoveryCode.parse('o123 4567 89ab cdef ghjk mnpq'), code);
    expect(RecoveryCode.parse('0I23-4567-89AB-CDEF-GHJK-MNPQ'), RecoveryCode.parse('0123-4567-89AB-CDEF-GHJK-MNPQ'));
    expect(RecoveryCode.parse('0L23-4567-89AB-CDEF-GHJK-MNPQ'), RecoveryCode.parse('0123-4567-89AB-CDEF-GHJK-MNPQ'));
  });

  test('falsche Länge oder Zeichen werden abgelehnt', () {
    expect(() => RecoveryCode.parse('0123-4567'), throwsFormatException);
    expect(() => RecoveryCode.parse('0123-4567-89AB-CDEF-GHJK-MNPU'), throwsFormatException);
    expect(RecoveryCode.tryParse('?'), isNull);
  });

  test('alle Bytewerte überleben die Kodierung', () {
    for (final seed in List.generate(50, (i) => i)) {
      final code = RecoveryCode.generate(Random(seed));
      expect(RecoveryCode.parse(code.display).bytes, code.bytes, reason: 'seed $seed');
    }
  });

  test('toString verrät den Code nicht', () {
    final code = RecoveryCode.generate(Random(3));
    expect(code.toString(), isNot(contains(code.compact)));
  });
}
