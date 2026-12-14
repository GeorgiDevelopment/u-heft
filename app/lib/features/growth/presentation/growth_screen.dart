import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/growth/presentation/widgets/growth_chart.dart';
import 'package:uheft/features/growth/presentation/widgets/measurement_sheet.dart';

double? valueOf(Measurement m, GrowthMeasure measure) => switch (measure) {
  GrowthMeasure.weight => m.weightG == null ? null : m.weightG! / 1000,
  GrowthMeasure.length => m.lengthMm == null ? null : m.lengthMm! / 10,
  GrowthMeasure.head => m.headMm == null ? null : m.headMm! / 10,
  GrowthMeasure.bmi => bmiOf(m.weightG, m.lengthMm),
};

class GrowthScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<GrowthScreen> createState() => _GrowthScreenState();
}

class _GrowthScreenState extends ConsumerState<GrowthScreen> {
  GrowthMeasure _measure = GrowthMeasure.weight;
  bool _corrected = true;

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    final all = ref.watch(measurementsProvider(child.id)).value ?? const <Measurement>[];
    final points = all.where((m) => valueOf(m, _measure) != null).toList();
    final preterm = isPreterm(child.gestationalWeeks);
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wachstum'),
        actions: [
          const ReferenceNote(),
          IconButton(
            tooltip: 'Messung eintragen',
            onPressed: () => showMeasurementSheet(context, ref, child),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: AsyncGate(
        state: ref.watch(childDataProvider),
        child: ListView(
          padding: listPadding(context, top: 0),
          children: [
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<GrowthMeasure>(
                showSelectedIcon: false,
                segments: [for (final m in GrowthMeasure.values) ButtonSegment(value: m, label: Text(m.shortLabel))],
                selected: {_measure},
                onSelectionChanged: (s) => setState(() => _measure = s.first),
              ),
            ),
            if (preterm)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Korrigiertes Alter verwenden'),
                subtitle: Text('Geboren in SSW ${child.gestationalWeeks}+${child.gestationalDays ?? 0}'),
                value: _corrected,
                onChanged: (v) => setState(() => _corrected = v),
              ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
                child: AspectRatio(
                  aspectRatio: 0.95,
                  child: GrowthChart(child: child, measure: _measure, points: points, corrected: _corrected),
                ),
              ),
            ),
            SectionTitle('Messwerte (${points.length})'),
            if (points.isEmpty)
              Text('Noch keine Werte – sie kommen aus den U-Untersuchungen oder über „+“.', style: t.muted)
            else
              Card(
                child: Column(
                  children: [
                    for (final m in points.reversed) MeasurementTile(child: child, measurement: m, measure: _measure),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
