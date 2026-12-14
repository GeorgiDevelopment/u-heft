import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/children/presentation/child_form_screen.dart';
import 'package:uheft/features/scan/domain/extractors.dart';
import 'package:uheft/features/scan/domain/page_classifier.dart';
import 'package:uheft/features/scan/presentation/widgets/scanned_page.dart';

/// Prüfansicht einer Seite: Erkennung, Zuordnung, Werte, Speichern.
class PageReviewView extends ConsumerWidget {
  const new({
    required this.page,
    required this.onboarding,
    required this.onSave,
    required this.onSkip,
    required this.onChanged,
    super.key,
  });

  final ScannedPage page;
  final bool onboarding;
  final VoidCallback onSave;
  final VoidCallback onSkip;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final x = page.extracted;
    final isCover = page.type.section == PageSection.cover;
    final def = page.examId == null ? null : examById[page.examId];
    final showMeasures = page.type.section == PageSection.results && (def?.results.hasMeasurements ?? false);

    Widget uncertain(Extracted<Object>? e) => e != null && e.isUncertain
        ? Tooltip(
            message: 'Bitte prüfen',
            child: Icon(Icons.warning_amber_rounded, color: t.colorScheme.error),
          )
        : const SizedBox.shrink();

    return ListView(
      padding: listPadding(context),
      children: [
        ClipRRect(
          borderRadius: AppRadius.button,
          child: GestureDetector(
            // Tippen öffnet die Seite groß – in der Liste würde Zoomen das Scrollen blockieren.
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) => Scaffold(
                  backgroundColor: Colors.black,
                  appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
                  body: InteractiveViewer(maxScale: 5, child: Center(child: Image.file(File(page.path)))),
                ),
              ),
            ),
            child: SizedBox(height: 260, child: Image.file(File(page.path), fit: BoxFit.contain)),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: Icon(page.type.confidence >= 0.6 ? Icons.auto_awesome_rounded : Icons.help_outline_rounded),
            title: Text(
              page.type.confidence < 0.2
                  ? 'Seite nicht erkannt'
                  : 'Erkannt: ${[if (page.type.examId != null) examById[page.type.examId]?.title, page.type.section.label].whereType<String>().join(' · ')}',
            ),
            subtitle: Text(
              page.ocrFailed
                  ? 'Die Texterkennung ist fehlgeschlagen. Du kannst die Seite trotzdem speichern oder neu fotografieren.'
                  : page.ocr.lines.isEmpty
                  ? 'Kein Text gefunden – Foto evtl. unscharf oder zu dunkel.'
                  : 'Bitte prüfe die Angaben unten.',
            ),
          ),
        ),
        if (isCover && onboarding) ...[
          const SectionTitle('Vom Deckblatt'),
          ListTile(title: const Text('Vorname'), trailing: Text(x.firstName?.value ?? '–')),
          ListTile(title: const Text('Name'), trailing: Text(x.lastName?.value ?? '–')),
          ListTile(
            title: const Text('Geburtstag'),
            trailing: Text(x.birthDate == null ? '–' : formatDate(x.birthDate!.value)),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.pushReplacement(
              Routes.childNew,
              extra: ChildPrefill(
                firstName: x.firstName?.value,
                lastName: x.lastName?.value,
                birthDate: x.birthDate?.value,
              ),
            ),
            child: const Text('Weiter – Angaben prüfen'),
          ),
        ] else if (onboarding) ...[
          const SizedBox(height: 16),
          const Text('Lege zuerst dein Kind an – danach kannst du alle Seiten scannen.'),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => context.pushReplacement(Routes.childNew), child: const Text('Kind anlegen')),
        ] else ...[
          const SectionTitle('Zu welcher Untersuchung gehört die Seite?'),
          DropdownButtonFormField<String?>(
            initialValue: page.examId,
            isExpanded: true,
            decoration: const InputDecoration(),
            items: [
              const DropdownMenuItem(child: Text('Allgemein (keine Untersuchung)')),
              for (final e in examCatalog.where((e) => e.inBooklet))
                DropdownMenuItem(value: e.id, child: Text('${e.title} · ${e.periodLabel}')),
            ],
            onChanged: (v) {
              page.examId = v;
              onChanged();
            },
          ),
          if (page.examId != null) ...[
            const SectionTitle('Erkannte Werte'),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(page.date == null ? 'Datum nicht erkannt' : formatDate(page.date!)),
              subtitle: Text(
                page.date == null && x.ignoredDate != null
                    ? 'Gefunden: ${formatDate(x.ignoredDate!)} – passt nicht zum Geburtsdatum, bitte prüfen'
                    : 'Datum der Untersuchung – tippen zum Ändern',
              ),
              trailing: uncertain(x.date),
              onTap: () async {
                final d = await pickDate(context, ref, initial: page.date, past: true);
                if (d != null) {
                  page.date = d;
                  onChanged();
                }
              },
            ),
            if (showMeasures) ...[
              const SizedBox(height: 8),
              TextField(
                controller: page.weight,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Gewicht', suffixText: 'g', suffixIcon: uncertain(x.weightG)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: page.length,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Größe', suffixText: 'cm', suffixIcon: uncertain(x.lengthMm)),
              ),
              if (def!.results.headCircumference) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: page.head,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Kopfumfang',
                    suffixText: 'cm',
                    suffixIcon: uncertain(x.headMm),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 8),
            Text(
              'Ankreuzfelder werden noch nicht automatisch erkannt. Du kannst sie danach unter „Bearbeiten“ übernehmen.',
              style: t.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: page.saved ? null : onSave,
            icon: Icon(page.saved ? Icons.check : Icons.lock_outline_rounded),
            label: Text(page.saved ? 'Gespeichert' : 'Übernehmen & verschlüsselt speichern'),
          ),
          TextButton(onPressed: onSkip, child: const Text('Seite überspringen')),
        ],
      ],
    );
  }
}
