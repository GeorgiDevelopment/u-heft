import 'package:uheft/domain/time/format.dart';

/// Wie eine Gewichtseingabe zu verstehen ist.
enum WeightUnit {
  grams,
  kilograms,

  /// Kleine Werte (< 200) sind Kilogramm, größere Gramm – z. B. „5,9“ oder „5890“.
  auto,
}

/// Körpermaße aus Texteingaben (deutsches Zahlenformat) in ganzzahligen
/// Einheiten: Gramm und Millimeter.
class MeasurementInput {
  const new({
    this.weightG,
    this.lengthMm,
    this.headMm,
    this.weightEntered = false,
    this.lengthEntered = false,
    this.headEntered = false,
  });

  factory parse({String weight = '', String length = '', String head = '', WeightUnit unit = WeightUnit.grams}) =>
      MeasurementInput(
        weightG: parseWeightG(weight, unit),
        lengthMm: parseCmToMm(length),
        headMm: parseCmToMm(head),
        weightEntered: weight.trim().isNotEmpty,
        lengthEntered: length.trim().isNotEmpty,
        headEntered: head.trim().isNotEmpty,
      );

  /// Plausible Bereiche für Kinder (0–18 Jahre).
  static const weightRangeG = (300, 60000);
  static const lengthRangeMm = (200, 1600);
  static const headRangeMm = (200, 650);

  final int? weightG;
  final int? lengthMm;
  final int? headMm;
  final bool weightEntered;
  final bool lengthEntered;
  final bool headEntered;

  bool get isEmpty => weightG == null && lengthMm == null && headMm == null;

  static int? parseWeightG(String text, WeightUnit unit) {
    final v = parseGermanNumber(text);
    if (v == null) return null;
    final kg = switch (unit) {
      WeightUnit.grams => false,
      WeightUnit.kilograms => true,
      WeightUnit.auto => v < 200,
    };
    return kg ? (v * 1000).round() : v.round();
  }

  static int? parseCmToMm(String text) {
    final v = parseGermanNumber(text);
    return v == null ? null : (v * 10).round();
  }

  static String formatWeight(int grams, {bool inKg = false}) =>
      inKg ? (grams / 1000).toString().replaceAll('.', ',') : '$grams';

  static String formatCm(int mm) => (mm / 10).toString().replaceAll('.', ',').replaceAll(RegExp(r',0$'), '');

  /// Fehlermeldung für die erste unplausible Angabe, sonst `null`.
  String? validationError({required bool hasDate}) {
    bool outside(int? v, (int, int) range) => v == null || v < range.$1 || v > range.$2;
    if (weightEntered && outside(weightG, weightRangeG)) return 'Gewicht bitte prüfen.';
    if (lengthEntered && outside(lengthMm, lengthRangeMm)) return 'Größe bitte prüfen (in cm).';
    if (headEntered && outside(headMm, headRangeMm)) return 'Kopfumfang bitte prüfen (in cm).';
    if (!isEmpty && !hasDate) return 'Bitte das Datum der Untersuchung eintragen.';
    return null;
  }
}
