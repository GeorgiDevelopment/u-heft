import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/catalog_types.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/catalog/form_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';
import 'package:uheft/features/examination/presentation/attachment_view.dart';
import 'package:uheft/features/growth/data/measurements_repository.dart';
import 'package:uheft/features/growth/presentation/widgets/percentile_chip.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';

class ResultSection extends ConsumerWidget {
  const new({required this.child, required this.def, required this.entry, required this.exam, super.key});

  final Child child;
  final ExamDefinition def;
  final ScheduleEntry entry;
  final Examination? exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = exam;
    final findings = e == null ? const <String, Object?>{} : ref.watch(findingsProvider(e.id)).value ?? const {};
    if (e == null || (e.performedDate == null && findings.isEmpty)) {
      final declined = entry.status == ExamStatus.declined;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            declined || entry.status == ExamStatus.missed
                ? 'Falls die Untersuchung doch stattgefunden hat, kannst du sie trotzdem eintragen.'
                : def.inBooklet
                ? 'Das Ergebnis kannst du aus dem gelben Heft abtippen oder die Seite scannen.'
                : 'Die J1 steht nicht im gelben Heft – die Befunde bleiben in der Praxis. '
                      'Trag hier ein, wann sie stattgefunden hat.',
            style: Theme.of(context).muted,
          ),
          const SizedBox(height: Gap.m),
          if (def.inBooklet) ...[
            FilledButton.icon(
              onPressed: () => scanForExam(context, def.id),
              icon: const Icon(Icons.document_scanner_rounded),
              label: const Text('Heftseiten scannen'),
            ),
            const SizedBox(height: Gap.s),
          ],
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.examEdit(def.id)),
            icon: const Icon(Icons.edit_note_rounded),
            label: const Text('Selbst eintragen'),
          ),
        ],
      );
    }
    final measurements = (ref.watch(measurementsProvider(child.id)).value ?? const <Measurement>[])
        .where((m) => m.examinationId == e.id)
        .toList();
    final sections = visibleForm(def.id);
    // Antippen bearbeitet – überall im Ergebnis, ohne eigenen Stift.
    void edit() => context.push(Routes.examEdit(def.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (def.hasOverallResult) _OverallResult(exam: e, onTap: edit),
        if (measurements.isNotEmpty) ...[
          const SectionTitle('Körpermaße'),
          AppCard(
            onTap: edit,
            child: MeasurementSummary(child: child, measurement: measurements.first),
          ),
        ],
        _Facts(def: def, exam: e, vaccinationsEnabled: ref.watch(vaccinationsEnabledProvider), onTap: edit),
        for (final s in sections.where((s) => s.items.any((i) => findings.containsKey(i.id))))
          _SectionFindings(section: s, values: findings, onTap: edit),
        _EmptySections(
          sections: sections.where((s) => !s.items.any((i) => findings.containsKey(i.id))).toList(),
          onTap: edit,
        ),
        if ((e.remarks ?? '').isNotEmpty) ...[
          const SectionTitle('Bemerkungen'),
          AppCard(onTap: edit, child: Text(e.remarks!)),
        ],
      ],
    );
  }
}

class _OverallResult extends StatelessWidget {
  const new({required this.exam, required this.onTap});

  final Examination exam;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final none = exam.noFindings;
    // Farben wie beim Status (je nach Hell/Dunkel lesbar).
    final ok = StatusStyle.of(ExamStatus.done, t.colorScheme).color;
    final watch = StatusStyle.of(ExamStatus.due, t.colorScheme).color;
    final (icon, color, title) = switch (none) {
      true => (Icons.check_circle_rounded, ok, 'Keine Auffälligkeiten'),
      false => (Icons.visibility_rounded, watch, 'Auffälligkeiten zur Beobachtung'),
      null => (Icons.help_outline_rounded, t.colorScheme.outline, 'Gesamtergebnis nicht eingetragen'),
    };
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: Gap.m),
              Expanded(child: Text(title, style: t.textTheme.titleLarge)),
            ],
          ),
          if ((exam.findingsText ?? '').isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            Text(exam.findingsText!, style: t.textTheme.bodyLarge),
          ],
          if ((exam.measuresText ?? '').isNotEmpty) ...[
            const SizedBox(height: Gap.m),
            Text('Vereinbarte Maßnahmen', style: t.textTheme.titleSmall),
            Text(exam.measuresText!, style: t.textTheme.bodyLarge),
          ],
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const new({required this.def, required this.exam, required this.vaccinationsEnabled, required this.onTap});

  final ExamDefinition def;
  final Examination exam;
  final bool vaccinationsEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = def.results;
    String yn(bool v) => v ? 'ja' : 'nein';
    final rows = <(IconData, String, String)>[
      if (r.developmentAssessment && exam.developmentAgeAppropriate != null)
        (Icons.directions_walk_rounded, 'Entwicklung altersgemäß', yn(exam.developmentAgeAppropriate!)),
      if (r.vaccinationCheck && exam.vaccinationComplete != null)
        (Icons.vaccines_outlined, 'Impfstatus vollständig', yn(exam.vaccinationComplete!)),
      if (r.vaccinationCheck && (exam.missingVaccinations ?? '').isNotEmpty)
        (Icons.playlist_add_check_rounded, 'Fehlende Impfungen', exam.missingVaccinations!),
      if (r.vitaminK && exam.vitaminKGiven != null)
        (Icons.water_drop_outlined, 'Vitamin-K-Prophylaxe gegeben', yn(exam.vitaminKGiven!)),
      if (exam.nextVaccinationDate != null)
        (Icons.event_rounded, VaccinationTexts.heftNextAppointment, formatDate(exam.nextVaccinationDate!)),
      if ((exam.relevantHistory ?? '').isNotEmpty)
        (Icons.history_edu_rounded, 'Relevante Vorgeschichte', exam.relevantHistory!),
    ];
    final showVaccinations = r.vaccinationCheck && vaccinationsEnabled;
    if (rows.isEmpty && !showVaccinations) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Gap.m),
      child: AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (icon, label, value) in rows)
              ListTile(leading: Icon(icon), title: Text(label), subtitle: Text(value), onTap: onTap),
            if (showVaccinations)
              ListTile(
                leading: const Icon(Icons.vaccines_outlined),
                title: const Text('Impfungen ansehen'),
                subtitle: const Text('Impfkalender und Einträge aus dem Impfausweis'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.go(Routes.vaccinationCalendar),
              ),
          ],
        ),
      ),
    );
  }
}

String describeValue(FormItem item, Object? value) {
  if (value is bool) return item.label;
  if (item.kind == ItemKind.date && value is String) {
    final d = DateTime.tryParse(value);
    return '${item.label}: ${d == null ? value : formatDate(d)}';
  }
  final unit = item.unit == null ? '' : ' ${item.unit}';
  return '${item.label}: $value$unit';
}

class _SectionFindings extends StatelessWidget {
  const new({required this.section, required this.values, required this.onTap});

  final FormSection section;
  final Map<String, Object?> values;
  final VoidCallback onTap;

  String get _emptyText => switch (section.kind) {
    SectionKind.examination ||
    SectionKind.dentalFindings ||
    SectionKind.screening ||
    SectionKind.interaction => 'Keine Auffälligkeiten dokumentiert',
    SectionKind.development => 'Alle Entwicklungsschritte erreicht',
    SectionKind.advice => 'Kein erweiterter Beratungsbedarf',
    _ => 'Nichts eingetragen',
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final groups = [for (final g in section.groups) (g, g.items.where((i) => values.containsKey(i.id)).toList())]
        .where((x) => x.$2.isNotEmpty)
        .toList();
    final isAdvice = section.kind == SectionKind.advice;
    // Im Heft sind nur nicht erreichte Schritte angekreuzt – nicht wie Erfolge aufzählen.
    final isDevelopment = section.kind == SectionKind.development;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(section.title),
        AppCard(
          onTap: onTap,
          child: groups.isEmpty
              ? Row(
                  children: [
                    Icon(Icons.check_rounded, color: t.colorScheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(child: Text(_emptyText, style: t.muted)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isDevelopment)
                      Row(
                        children: [
                          Icon(Icons.hourglass_bottom_rounded, color: t.colorScheme.tertiary),
                          const SizedBox(width: 8),
                          Expanded(child: Text('Noch nicht erreicht', style: t.textTheme.titleMedium)),
                        ],
                      ),
                    for (final (g, items) in groups) ...[
                      if (g.title.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4, bottom: 4),
                          child: Text(g.title, style: t.textTheme.titleSmall?.copyWith(color: t.colorScheme.primary)),
                        ),
                      if (isAdvice)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [for (final i in items) Chip(label: Text(describeValue(i, values[i.id])))],
                        )
                      else
                        for (final i in items)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 12, right: 8),
                                child: Icon(Icons.circle, size: 8, color: t.colorScheme.tertiary),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 6),
                                  child: Text(describeValue(i, values[i.id]), style: t.textTheme.bodyLarge),
                                ),
                              ),
                              if (i.glossaryKey != null) GlossaryButton(i.glossaryKey!),
                            ],
                          ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

/// Fasst Abschnitte ohne Einträge in einer Zeile zusammen – das Heft
/// dokumentiert nur Auffälligkeiten (auch nicht erreichte Entwicklungsschritte),
/// leere Abschnitte sind der Normalfall.
class _EmptySections extends StatelessWidget {
  const new({required this.sections, required this.onTap});

  final List<FormSection> sections;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Gap.l),
      child: AppCard(
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_rounded, color: t.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Keine Auffälligkeiten dokumentiert', style: t.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(sections.map((s) => s.title).join(' · '), style: t.muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
