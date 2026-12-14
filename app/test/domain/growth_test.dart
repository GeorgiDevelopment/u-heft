import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';

// Rechenkern für Perzentilkurven – mit einer kleinen Test-Tabelle, weil derzeit keine Referenz
// mitgeliefert wird. Werte so gewählt, dass sie sich von Hand nachrechnen lassen.
const _csv = '''
measure,sex,age_months,L,M,S
weight,m,0,1,3.5,0.1
weight,m,2,1,5.5,0.1
length,f,0,0,50,0.04
length,f,12,0,74,0.04
''';

void main() {
  final reference = GrowthReference.fromCsv(name: 'Test', source: 'Test', csv: _csv);

  test('Tabellenbereich und unterstützte Maße', () {
    expect(reference.ageRange(GrowthMeasure.weight, Sex.male), (0.0, 2.0));
    expect(reference.supports(GrowthMeasure.weight, Sex.female), isFalse);
    expect(reference.supports(GrowthMeasure.length, Sex.female), isTrue);
  });

  test('Median entspricht P50, z-Score nach Cole', () {
    expect(reference.percentile(GrowthMeasure.weight, Sex.male, 0, 3.5), closeTo(50, 0.01));
    // L = 1: z = (x/M − 1)/S → 3,85 kg bei M 3,5 und S 0,1 ergibt z = 1.
    expect(reference.lmsAt(GrowthMeasure.weight, Sex.male, 0)!.zScore(3.85), closeTo(1, 1e-9));
    // L = 0: logarithmisch.
    final lms = reference.lmsAt(GrowthMeasure.length, Sex.female, 0)!;
    expect(lms.valueAt(lms.zScore(52)), closeTo(52, 1e-9));
  });

  test('Interpolation zwischen Stützstellen und außerhalb des Bereichs', () {
    expect(reference.lmsAt(GrowthMeasure.weight, Sex.male, 1)!.m, closeTo(4.5, 1e-9));
    expect(reference.percentile(GrowthMeasure.weight, Sex.male, 3, 6), isNull);
    final p97 = reference.curve(GrowthMeasure.length, Sex.female, 97, step: 12);
    expect(p97.map((e) => e.$1), [0.0, 12.0]);
  });

  test('Normalverteilung und Umkehrung', () {
    expect(normalCdf(0), closeTo(0.5, 1e-7));
    expect(normalCdf(1.881), closeTo(0.97, 0.001));
    expect(inverseNormalCdf(0.03), closeTo(-1.881, 0.001));
    expect(describePercentile(1.5), contains('unter P3'));
    expect(describePercentile(50), contains('üblichen'));
  });
}
