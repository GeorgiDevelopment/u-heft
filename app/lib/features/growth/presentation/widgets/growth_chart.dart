import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/growth/application/growth_reference.dart';
import 'package:uheft/features/growth/presentation/growth_screen.dart';
import 'package:uheft/features/growth/presentation/widgets/percentile_chip.dart';

class ReferenceNote extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ref0 = ref.watch(growthReferenceProvider).value;
    final child = ref.watch(currentChildProvider);
    final text = ref0 == null
        ? 'Die Kurve zeigt den Verlauf eurer Messwerte. Perzentilkurven zum Vergleich findest du im gelben Heft.'
        : child != null && sexOf(child) == null
        ? 'Für Perzentilkurven bitte beim Kind „Mädchen“ oder „Junge“ wählen.'
        : 'Linien: Perzentilen P3, P10, P50, P90, P97 · Quelle: ${ref0.source}.';
    return InfoButton(title: 'Wachstumskurve', text: text);
  }
}

class GrowthChart extends ConsumerWidget {
  const new({required this.child, required this.measure, required this.points, required this.corrected, super.key});

  final Child child;
  final GrowthMeasure measure;
  final List<Measurement> points;
  final bool corrected;

  static const _percentiles = [3.0, 10.0, 50.0, 90.0, 97.0];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final reference = ref.watch(growthReferenceProvider).value;
    final sex = sexOf(child);
    final spots = [
      for (final m in points) FlSpot(growthAgeMonths(child, m.date, corrected: corrected), valueOf(m, measure)!),
    ];
    final ageNow = growthAgeMonths(child, ref.watch(todayProvider), corrected: corrected);
    final range = sex == null ? null : reference?.ageRange(measure, sex);
    final maxSpot = spots.isEmpty ? 0.0 : spots.map((s) => s.x).reduce(math.max);
    var maxX = math.max(12, ((math.max(ageNow, maxSpot) + 6) / 6).ceil() * 6).toDouble();
    if (range != null) maxX = math.min(maxX, range.$2);
    final minX = range?.$1 ?? 0.0;

    final curves = <LineChartBarData>[];
    if (reference != null && sex != null && reference.supports(measure, sex)) {
      for (final p in _percentiles) {
        final pts = reference.curve(measure, sex, p, step: maxX > 36 ? 2 : 1).where((e) => e.$1 <= maxX).toList();
        curves.add(
          LineChartBarData(
            spots: [for (final (x, y) in pts) FlSpot(x, y)],
            isCurved: true,
            barWidth: p == 50 ? 2 : 1,
            color: t.colorScheme.outline.withValues(alpha: p == 50 ? 0.9 : 0.5),
            dashArray: p == 50 ? null : [4, 4],
            dotData: const FlDotData(show: false),
          ),
        );
      }
    }
    final allY = [for (final c in curves) ...c.spots.map((s) => s.y), ...spots.map((s) => s.y)];
    if (allY.isEmpty) {
      return Center(child: Text('Noch keine Daten für ${measure.label}', style: t.textTheme.bodyMedium));
    }
    final minY = (allY.reduce(math.min) * 0.95).floorToDouble();
    final maxY = (allY.reduce(math.max) * 1.03).ceilToDouble();
    final childColor = t.colorScheme.primary;

    return Semantics(
      label: '${measure.label}-Kurve mit ${spots.length} Messpunkten',
      child: LineChart(
        LineChartData(
          minX: minX,
          maxX: maxX,
          minY: minY,
          maxY: maxY,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (items) => [
                for (final i in items)
                  // fl_chart braucht einen Eintrag (auch null) je Punkt – ein if-Element würde Einträge weglassen.
                  // ignore: prefer_if_elements_to_conditional_expressions
                  i.barIndex == curves.length
                      ? LineTooltipItem(
                          '${i.y.toStringAsFixed(measure == GrowthMeasure.weight ? 2 : 1)} ${measure.unit}',
                          t.textTheme.labelLarge!.copyWith(color: t.colorScheme.onInverseSurface),
                        )
                      : null,
              ],
            ),
          ),
          gridData: FlGridData(
            verticalInterval: maxX > 24 ? 12 : 3,
            getDrawingHorizontalLine: (_) =>
                FlLine(color: t.colorScheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 0.5),
            getDrawingVerticalLine: (_) =>
                FlLine(color: t.colorScheme.outlineVariant.withValues(alpha: 0.4), strokeWidth: 0.5),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              axisNameWidget: Text(measure.unit, style: t.textTheme.labelSmall),
              sideTitles: const SideTitles(showTitles: true, reservedSize: 36),
            ),
            bottomTitles: AxisTitles(
              axisNameWidget: Text(maxX > 24 ? 'Alter in Jahren' : 'Alter in Monaten', style: t.textTheme.labelSmall),
              sideTitles: SideTitles(
                showTitles: true,
                interval: maxX > 24 ? 12 : 3,
                getTitlesWidget: (v, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(maxX > 24 ? '${(v / 12).round()}' : '${v.round()}', style: t.textTheme.labelSmall),
                ),
              ),
            ),
          ),
          lineBarsData: [
            ...curves,
            LineChartBarData(
              spots: spots..sort((a, b) => a.x.compareTo(b.x)),
              color: childColor,
              barWidth: 3,
              dotData: FlDotData(
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 5,
                  color: childColor,
                  strokeWidth: 2,
                  strokeColor: t.colorScheme.surface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
