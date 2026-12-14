import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/catalog/superseded_items.dart';
import 'package:uheft/domain/measurement/measurement_input.dart';

void main() {
  group('MeasurementInput', () {
    test('Einheiten', () {
      expect(MeasurementInput.parseWeightG('3280', WeightUnit.grams), 3280);
      expect(MeasurementInput.parseWeightG('5,89', WeightUnit.kilograms), 5890);
      expect(MeasurementInput.parseWeightG('6,1', WeightUnit.auto), 6100);
      expect(MeasurementInput.parseWeightG('5890', WeightUnit.auto), 5890);
      expect(MeasurementInput.parseCmToMm('52,5'), 525);
      expect(MeasurementInput.parseCmToMm(''), isNull);
    });

    test('Formatierung', () {
      expect(MeasurementInput.formatWeight(5890, inKg: true), '5,89');
      expect(MeasurementInput.formatWeight(3280), '3280');
      expect(MeasurementInput.formatCm(520), '52');
      expect(MeasurementInput.formatCm(525), '52,5');
    });

    test('Plausibilität', () {
      String? check(String w, String l, String h, {bool date = true}) =>
          MeasurementInput.parse(weight: w, length: l, head: h).validationError(hasDate: date);
      expect(check('3280', '52', '35'), isNull);
      expect(check('32800000', '', ''), 'Gewicht bitte prüfen.');
      expect(check('abc', '', ''), 'Gewicht bitte prüfen.');
      expect(check('', '5', ''), 'Größe bitte prüfen (in cm).');
      expect(check('', '', '90'), 'Kopfumfang bitte prüfen (in cm).');
      expect(check('3280', '', '', date: false), 'Bitte das Datum der Untersuchung eintragen.');
      expect(check('', '', '', date: false), isNull);
    });
  });

  group('adoptSuperseded', () {
    test('übernimmt Altwerte in leere Hauptfelder', () {
      final r = adoptSuperseded(
        findings: {
          'u1.other.vitamin_k.given': 'ja',
          'u1.exam.findings.weight': 3280,
          'u1.exam.findings.length': 51.5,
          'z2.measures.remarks': 'Fluorid',
          'u1.other.vitamin_k.dose': '2 mg oral',
        },
      );
      expect(r.findings, {'u1.other.vitamin_k.dose': '2 mg oral'});
      expect(r.vitaminK, isTrue);
      expect(r.weight, '3280');
      expect(r.length, '51,5');
      expect(r.remarks, 'Fluorid');
    });

    test('Hauptfelder haben Vorrang, Bemerkungen werden ergänzt', () {
      final r = adoptSuperseded(
        findings: {'u1.other.vitamin_k.given': 'nein', 'u1.exam.findings.weight': 3000, 'z1.measures.remarks': 'B'},
        vitaminK: true,
        weight: '3280',
        remarks: 'A',
      );
      expect(r.vitaminK, isTrue);
      expect(r.weight, '3280');
      expect(r.remarks, 'A\nB');
    });
  });
}
