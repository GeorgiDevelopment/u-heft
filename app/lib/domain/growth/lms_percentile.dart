import 'dart:math' as math;

enum Sex { male, female }

enum GrowthMeasure {
  weight('Gewicht', 'Gewicht', 'kg'),
  length('Größe', 'Größe', 'cm'),
  head('Kopfumfang', 'Kopf', 'cm'),
  bmi('BMI', 'BMI', 'kg/m²');

  new(this.label, this.shortLabel, this.unit);

  final String label;
  final String shortLabel;
  final String unit;
}

/// Ein Stützpunkt der LMS-Tabelle.
class LmsPoint {
  const new(this.ageMonths, this.l, this.m, this.s);

  final double ageMonths;
  final double l;
  final double m;
  final double s;

  /// z-Score eines Messwerts nach Cole (1990).
  double zScore(double value) {
    if (l.abs() < 1e-9) return math.log(value / m) / s;
    return (math.pow(value / m, l) - 1) / (l * s);
  }

  /// Messwert, der einem z-Score entspricht.
  double valueAt(double z) {
    if (l.abs() < 1e-9) return m * math.exp(s * z);
    return m * math.pow(1 + l * s * z, 1 / l);
  }
}

/// Wachstumsreferenz (z. B. WHO, Kromeyer-Hauschild) – austauschbar.
class GrowthReference {
  new({required this.name, required this.source, required Map<(GrowthMeasure, Sex), List<LmsPoint>> tables})
    : _tables = {
        for (final e in tables.entries) e.key: (List.of(e.value)..sort((a, b) => a.ageMonths.compareTo(b.ageMonths))),
      };

  /// Erwartet CSV-Zeilen `measure,sex,age_months,L,M,S` (sex: m/f).
  factory fromCsv({required String name, required String source, required String csv}) {
    final tables = <(GrowthMeasure, Sex), List<LmsPoint>>{};
    for (final raw in csv.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith('measure')) continue;
      final f = line.split(',');
      final measure = GrowthMeasure.values.byName(f[0]);
      final sex = f[1] == 'm' ? Sex.male : Sex.female;
      tables
          .putIfAbsent((measure, sex), () => [])
          .add(LmsPoint(double.parse(f[2]), double.parse(f[3]), double.parse(f[4]), double.parse(f[5])));
    }
    return GrowthReference(name: name, source: source, tables: tables);
  }

  final String name;
  final String source;
  final Map<(GrowthMeasure, Sex), List<LmsPoint>> _tables;

  bool supports(GrowthMeasure measure, Sex sex) => _tables.containsKey((measure, sex));

  (double, double)? ageRange(GrowthMeasure measure, Sex sex) {
    final t = _tables[(measure, sex)];
    if (t == null || t.isEmpty) return null;
    return (t.first.ageMonths, t.last.ageMonths);
  }

  /// Linear interpolierte LMS-Werte; `null` außerhalb des Tabellenbereichs.
  LmsPoint? lmsAt(GrowthMeasure measure, Sex sex, double ageMonths) {
    final t = _tables[(measure, sex)];
    if (t == null || t.isEmpty) return null;
    if (ageMonths < t.first.ageMonths || ageMonths > t.last.ageMonths) return null;
    for (var i = 0; i < t.length - 1; i++) {
      final a = t[i];
      final b = t[i + 1];
      if (ageMonths >= a.ageMonths && ageMonths <= b.ageMonths) {
        final span = b.ageMonths - a.ageMonths;
        final f = span == 0 ? 0.0 : (ageMonths - a.ageMonths) / span;
        double lerp(double x, double y) => x + (y - x) * f;
        return LmsPoint(ageMonths, lerp(a.l, b.l), lerp(a.m, b.m), lerp(a.s, b.s));
      }
    }
    return t.last;
  }

  /// Perzentil (0–100) eines Messwerts; `null` ohne Referenzdaten.
  double? percentile(GrowthMeasure measure, Sex sex, double ageMonths, double value) {
    final lms = lmsAt(measure, sex, ageMonths);
    if (lms == null || value <= 0) return null;
    return normalCdf(lms.zScore(value)) * 100;
  }

  /// Kurvenpunkte für ein Perzentil, z. B. P3/P50/P97.
  List<(double, double)> curve(GrowthMeasure measure, Sex sex, double percentile, {double step = 1}) {
    final range = ageRange(measure, sex);
    if (range == null) return const [];
    final z = inverseNormalCdf(percentile / 100);
    final points = <(double, double)>[];
    for (var age = range.$1; age <= range.$2 + 1e-9; age += step) {
      final lms = lmsAt(measure, sex, age);
      if (lms != null) points.add((age, lms.valueAt(z)));
    }
    return points;
  }
}

/// Standard-Normalverteilung (Abramowitz/Stegun 7.1.26, Fehler < 1.5e-7).
double normalCdf(double z) {
  final x = z.abs() / math.sqrt2;
  final t = 1 / (1 + 0.3275911 * x);
  final y =
      1 -
      (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) *
          t *
          math.exp(-x * x);
  return z >= 0 ? 0.5 * (1 + y) : 0.5 * (1 - y);
}

/// Umkehrfunktion der Normalverteilung (Acklam), ausreichend genau für Kurven.
double inverseNormalCdf(double p) {
  if (p <= 0 || p >= 1) throw ArgumentError.value(p, 'p', 'muss in (0, 1) liegen');
  const a = [
    -39.69683028665376,
    220.9460984245205,
    -275.9285104469687,
    138.3577518672690,
    -30.66479806614716,
    2.506628277459239,
  ];
  const b = [-54.47609879822406, 161.5858368580409, -155.6989798598866, 66.80131188771972, -13.28068155288572];
  const c = [
    -0.007784894002430293,
    -0.3223964580411365,
    -2.400758277161838,
    -2.549732539343734,
    4.374664141464968,
    2.938163982698783,
  ];
  const d = [0.007784695709041462, 0.3224671290700398, 2.445134137142996, 3.754408661907416];
  const low = 0.02425;
  if (p < low) {
    final q = math.sqrt(-2 * math.log(p));
    return (((((c[0] * q + c[1]) * q + c[2]) * q + c[3]) * q + c[4]) * q + c[5]) /
        ((((d[0] * q + d[1]) * q + d[2]) * q + d[3]) * q + 1);
  }
  if (p > 1 - low) {
    final q = math.sqrt(-2 * math.log(1 - p));
    return -(((((c[0] * q + c[1]) * q + c[2]) * q + c[3]) * q + c[4]) * q + c[5]) /
        ((((d[0] * q + d[1]) * q + d[2]) * q + d[3]) * q + 1);
  }
  final q = p - 0.5;
  final r = q * q;
  return (((((a[0] * r + a[1]) * r + a[2]) * r + a[3]) * r + a[4]) * r + a[5]) *
      q /
      (((((b[0] * r + b[1]) * r + b[2]) * r + b[3]) * r + b[4]) * r + 1);
}

/// Einordnung für Eltern – bewusst neutral formuliert.
String describePercentile(double p) {
  final rounded = p.clamp(0.1, 99.9);
  if (rounded < 3) return 'unter P3 – bitte mit der Praxis besprechen';
  if (rounded > 97) return 'über P97 – bitte mit der Praxis besprechen';
  return 'P${rounded.round()} – im üblichen Bereich';
}
