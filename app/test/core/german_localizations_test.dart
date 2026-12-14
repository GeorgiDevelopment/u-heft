import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/time/german_localizations.dart';

void main() {
  test('Datumseingabe mit und ohne führende Null', () {
    expect(parseGermanDate('05.03.2026'), DateTime(2026, 3, 5));
    expect(parseGermanDate('5.3.2026'), DateTime(2026, 3, 5));
    expect(parseGermanDate(' 30.03.26 '), DateTime(2026, 3, 30));
  });

  test('ungültige Eingaben', () {
    expect(parseGermanDate('31.02.2026'), isNull);
    expect(parseGermanDate('2026-03-05'), isNull);
    expect(parseGermanDate(''), isNull);
    expect(parseGermanDate(null), isNull);
  });
}
