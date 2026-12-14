import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_series_sheet.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_style.dart';
import 'package:uheft/features/vaccination/presentation/widgets/vaccination_entries_section.dart';

/// Impfungen je Impfstoff: Fortschritt jeder Serie und ihr nächster Schritt.
class VaccinationSeriesList extends ConsumerWidget {
  const new({required this.child, super.key});

  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(vaccinationsProvider(child.id)).value ?? const <Vaccination>[];
    final series = ref.watch(vaccinationStatusProvider).where((s) => s.isRelevant).toList();
    int byNext(SeriesStatus a, SeriesStatus b) =>
        (a.nextDate ?? DateTime(9999)).compareTo(b.nextDate ?? DateTime(9999));
    final skipped = series.where((s) => s.skipped && !s.complete).toList();
    final open = series.where((s) => !s.skipped && !s.complete && s.status != DoseStatus.later).toList()..sort(byNext);
    final later = series.where((s) => !s.skipped && !s.complete && s.status == DoseStatus.later).toList()..sort(byNext);
    final complete = series.where((s) => s.complete).toList();
    // Eingetragene Impftermine je Dosis.
    final visits = {
      for (final v in ref.watch(vaccinationVisitsListProvider))
        for (final k in v.doses) k: v,
    };
    Widget card(SeriesStatus s) =>
        _SeriesCard(series: s, visits: visits, onTap: () => showVaccinationSeriesSheet(context, ref, child, s, visits));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (open.isNotEmpty) ...[const SizedBox(height: Gap.s), for (final s in open) card(s)],
        if (later.isNotEmpty) ...[const SectionTitle(VaccinationTexts.later), for (final s in later) card(s)],
        if (complete.isNotEmpty) ...[const SectionTitle('Abgeschlossen'), for (final s in complete) card(s)],
        if (skipped.isNotEmpty) ...[const SectionTitle(VaccinationTexts.skipped), for (final s in skipped) card(s)],
        VaccinationEntriesSection(entries: entries),
      ],
    );
  }
}

/// Eine Serie: Titel mit „1 von 3“, Punkte je Dosis, eine Zeile zum nächsten Schritt.
class _SeriesCard extends StatelessWidget {
  const new({required this.series, required this.visits, required this.onTap});

  final SeriesStatus series;

  /// Eingetragene Impftermine je Dosis.
  final Map<DoseKey, VaccinationVisit> visits;
  final VoidCallback onTap;

  VaccinationVisit? _visitOf(DoseState d) =>
      d.status == DoseStatus.done ? null : visits[DoseKey(series.series.id, d.number)];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = series.series;
    final next = series.next;
    final nextVisit = next == null ? null : _visitOf(next);
    // Nicht mehr vorgesehene Dosen zählen nicht mit.
    final doses = series.doses.where((d) => d.status != DoseStatus.closed).toList();
    final planned = StatusStyle.of(ExamStatus.planned, t.colorScheme).color;
    final attention = next != null && next.status.isActionable;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.s),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(s.title, style: t.textTheme.titleMedium)),
                Text(VaccinationTexts.progress(series.doneCount, doses.length), style: t.muted),
              ],
            ),
            if (s.kind == SeriesKind.prophylaxis) Text(VaccinationTexts.prophylaxisLabel, style: t.muted),
            const SizedBox(height: Gap.s),
            Semantics(
              label: '${VaccinationTexts.progress(series.doneCount, doses.length)} Impfungen',
              child: ExcludeSemantics(
                child: Row(
                  children: [
                    for (final d in doses)
                      Padding(
                        padding: const EdgeInsets.only(right: Gap.xs),
                        child: _Dot(
                          color: switch (d.status) {
                            DoseStatus.done => StatusStyle.of(ExamStatus.done, t.colorScheme).color,
                            _ when _visitOf(d) != null => planned,
                            _ => t.colorScheme.outlineVariant,
                          },
                          filled: d.status == DoseStatus.done || _visitOf(d) == null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (next != null) ...[
              const SizedBox(height: Gap.s),
              Row(
                children: [
                  if (series.skipped) ...[
                    Icon(Icons.do_not_disturb_on_outlined, size: 18, color: t.colorScheme.outline),
                    const SizedBox(width: Gap.xs),
                    const Expanded(child: Text(VaccinationTexts.skipped)),
                  ] else ...[
                    if (nextVisit != null) ...[
                      Icon(Icons.event_available_rounded, size: 18, color: planned),
                      const SizedBox(width: Gap.xs),
                    ],
                    Expanded(
                      child: Text(
                        '${next.spec.label}: ${nextVisit != null ? VaccinationTexts.appointment(nextVisit.date, nextVisit.time) : VaccinationTexts.status(next)}',
                      ),
                    ),
                    if (attention && nextVisit == null) ...[
                      const SizedBox(width: Gap.s),
                      VaccinationStatusChip(next.status),
                    ],
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Punkt je Dosis: gefüllt (geimpft bzw. offen) oder als Ring (Termin geplant).
class _Dot extends StatelessWidget {
  const new({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: filled ? color : null,
      border: filled ? null : Border.all(color: color, width: 2),
    ),
  );
}
