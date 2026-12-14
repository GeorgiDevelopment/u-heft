import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/growth/application/growth_reference.dart';

/// Alter für Perzentile – bei Frühgeborenen korrigiert.
double growthAgeMonths(Child child, DateTime at, {bool corrected = true}) {
  final weeks = child.gestationalWeeks;
  final birth = corrected && isPreterm(weeks)
      ? correctedBirthDate(child.birthDate, gestationalWeeks: weeks!, gestationalDays: child.gestationalDays ?? 0)
      : child.birthDate;
  return ageInMonthsDecimal(birth, at);
}

/// Perzentil eines Werts oder `null`, wenn keine Referenz verfügbar ist.
final percentileProvider = Provider.autoDispose.family<double?, (Child, GrowthMeasure, DateTime, double)>((ref, args) {
  final (child, measure, date, value) = args;
  final reference = ref.watch(growthReferenceProvider).value;
  final sex = sexOf(child);
  if (reference == null || sex == null) return null;
  return reference.percentile(measure, sex, growthAgeMonths(child, date), value);
});

class PercentileChip extends StatelessWidget {
  const new(this.percentile, {super.key});

  final double percentile;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final outside = percentile < 3 || percentile > 97;
    final color = outside ? t.colorScheme.error : t.colorScheme.onSurfaceVariant;
    final label = percentile < 1
        ? '< P1'
        : percentile > 99
        ? '> P99'
        : 'P${percentile.round()}';
    return Tooltip(
      message: describePercentile(percentile),
      child: Container(
        margin: const EdgeInsets.only(top: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.5)),
          borderRadius: AppRadius.small,
        ),
        child: Text(label, style: t.textTheme.labelSmall?.copyWith(color: color)),
      ),
    );
  }
}

class MeasurementSummary extends ConsumerWidget {
  const new({required this.child, required this.measurement, super.key});

  final Child child;
  final Measurement measurement;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = measurement;
    final bmi = bmiOf(m.weightG, m.lengthMm);
    Widget cell(String label, String? value, GrowthMeasure measure, double? raw) {
      if (value == null) return const SizedBox.shrink();
      final p = raw == null ? null : ref.watch(percentileProvider((child, measure, m.date, raw)));
      return Padding(
        padding: const EdgeInsets.only(right: 24, bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ValueTile(label: label, value: value),
            if (p != null) PercentileChip(p),
          ],
        ),
      );
    }

    return Wrap(
      children: [
        cell(
          'Gewicht',
          m.weightG == null ? null : formatWeightG(m.weightG!),
          GrowthMeasure.weight,
          m.weightG == null ? null : m.weightG! / 1000,
        ),
        cell(
          'Größe',
          m.lengthMm == null ? null : formatCm(m.lengthMm!),
          GrowthMeasure.length,
          m.lengthMm == null ? null : m.lengthMm! / 10,
        ),
        cell(
          'Kopfumfang',
          m.headMm == null ? null : formatCm(m.headMm!),
          GrowthMeasure.head,
          m.headMm == null ? null : m.headMm! / 10,
        ),
        if (bmi != null && ageInMonthsDecimal(child.birthDate, m.date) >= 20)
          cell('BMI', formatBmi(bmi), GrowthMeasure.bmi, bmi),
      ],
    );
  }
}
