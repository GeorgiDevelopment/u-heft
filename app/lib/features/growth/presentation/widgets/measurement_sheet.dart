import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/growth/lms_percentile.dart';
import 'package:uheft/domain/measurement/measurement_input.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/growth/presentation/growth_screen.dart';
import 'package:uheft/features/growth/presentation/widgets/percentile_chip.dart';

class MeasurementTile extends ConsumerWidget {
  const new({required this.child, required this.measurement, required this.measure, super.key});

  final Child child;
  final Measurement measurement;
  final GrowthMeasure measure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = valueOf(measurement, measure)!;
    final p = ref.watch(percentileProvider((child, measure, measurement.date, v)));
    final exams = ref.watch(examinationsProvider(child.id)).value ?? const [];
    final exam = exams.where((e) => e.id == measurement.examinationId).firstOrNull;
    final text = switch (measure) {
      GrowthMeasure.weight => formatWeightG(measurement.weightG!),
      GrowthMeasure.length => formatCm(measurement.lengthMm!),
      GrowthMeasure.head => formatCm(measurement.headMm!),
      GrowthMeasure.bmi => formatBmi(v),
    };
    return ListTile(
      title: Text(text, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        '${formatDate(measurement.date)} · ${ageLabel(child.birthDate, measurement.date)}'
        '${exam == null ? '' : ' · ${examById[exam.examId]?.title ?? ''}'}',
      ),
      trailing: p == null ? null : PercentileChip(p),
      onTap: () => showMeasurementSheet(context, ref, child, existing: measurement),
    );
  }
}

Future<void> showMeasurementSheet(BuildContext context, WidgetRef ref, Child child, {Measurement? existing}) {
  final weight = TextEditingController(
    text: existing?.weightG == null ? '' : MeasurementInput.formatWeight(existing!.weightG!, inKg: true),
  );
  final length = TextEditingController(
    text: existing?.lengthMm == null ? '' : MeasurementInput.formatCm(existing!.lengthMm!),
  );
  final head = TextEditingController(
    text: existing?.headMm == null ? '' : MeasurementInput.formatCm(existing!.headMm!),
  );
  final today = ref.read(todayProvider);
  var date = existing?.date ?? today;
  return showAppSheet<void>(
    context,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => AppSheetBody(
        header: Text(
          existing == null ? 'Neue Messung' : 'Messung bearbeiten',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(formatDate(date)),
              subtitle: const Text('Datum der Messung'),
              onTap: () async {
                final d = await pickDate(context, ref, initial: date, first: child.birthDate, past: true);
                if (d != null) setState(() => date = d);
              },
            ),
            TextField(
              controller: weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Gewicht', suffixText: 'kg'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: length,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Größe', suffixText: 'cm'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: head,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Kopfumfang', suffixText: 'cm'),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () async {
                // Gramm-Eingaben (z. B. „3280“) werden automatisch erkannt.
                final m = MeasurementInput.parse(
                  weight: weight.text,
                  length: length.text,
                  head: head.text,
                  unit: WeightUnit.auto,
                );
                if (m.isEmpty && !m.weightEntered && !m.lengthEntered && !m.headEntered) {
                  Navigator.pop(sheet);
                  return;
                }
                final error = m.validationError(hasDate: true);
                if (error != null) {
                  // Als Dialog: Eine Snackbar läge unter Sheet und Tastatur.
                  await alert(context, title: 'Bitte prüfen', message: error);
                  return;
                }
                await ref
                    .read(measurementsRepositoryProvider)
                    .save(
                      id: existing?.id,
                      examinationId: existing?.examinationId,
                      childId: child.id,
                      date: date,
                      weightG: m.weightG,
                      lengthMm: m.lengthMm,
                      headMm: m.headMm,
                    );
                if (sheet.mounted) Navigator.pop(sheet);
              },
              child: const Text('Speichern'),
            ),
            if (existing != null)
              TextButton(
                onPressed: () async {
                  if (!await confirm(context, title: 'Messung löschen?', action: 'Löschen')) return;
                  await ref.read(measurementsRepositoryProvider).remove(existing.id);
                  if (sheet.mounted) Navigator.pop(sheet);
                },
                child: const Text('Messung löschen'),
              ),
          ],
        ),
      ),
    ),
  );
}
