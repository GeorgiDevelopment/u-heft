import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/model_extensions.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/core/share/share_pdf.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_catalog.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/examination/application/schedule_providers.dart';
import 'package:uheft/features/participation_card/application/heft_summary_export.dart';
import 'package:uheft/features/participation_card/application/pdf_export.dart';
import 'package:uheft/features/vaccination/application/vaccination_providers.dart';
import 'package:uheft/features/vaccination/data/vaccinations_repository.dart';

class ParticipationCardScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ParticipationCardScreen> createState() => _ParticipationCardScreenState();
}

class _ParticipationCardScreenState extends ConsumerState<ParticipationCardScreen> {
  bool _dental = false;
  bool _busy = false;

  Future<void> _share() async {
    final child = ref.read(currentChildProvider);
    if (child == null) return;
    setState(() => _busy = true);
    try {
      final bytes = await buildParticipationCard(
        child: child,
        schedule: ref.read(scheduleProvider),
        includeDental: _dental,
        measlesDates: _measlesDates(child.id),
      );
      if (!mounted) return;
      await sharePdf(bytes, 'Teilnahmekarte_${child.firstName}.pdf', context: context);
    } on Object {
      if (mounted) showSnack(context, 'Die PDF konnte nicht erstellt oder geteilt werden. Bitte erneut versuchen.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Eingetragene Masern-Impfungen – nur wenn ausdrücklich gewünscht.
  List<DateTime> _measlesDates(String childId) {
    if (!ref.read(vaccinationsEnabledProvider)) return const [];
    if (!(ref.read(boolSettingProvider(AppSettings.measlesOnCard)).value ?? false)) return const [];
    return [
      for (final v in ref.read(vaccinationsProvider(childId)).value ?? const <Vaccination>[])
        if (v.standardVaccine.antigenIds.contains(Antigens.measles.id)) v.date,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    // Damit die Einträge beim Teilen schon geladen sind.
    ref.watch(vaccinationsProvider(child.id));
    final schedule = ref
        .watch(scheduleProvider)
        .where(
          (e) =>
              (e.definition.kind == ExamKind.pediatric && e.definition.id != 'U1') ||
              (_dental && e.definition.kind == ExamKind.dental),
        )
        .toList();
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Teilnahmekarte'),
        actions: const [
          InfoButton(
            title: 'Teilnahmekarte',
            text:
                'Kita, Schule oder Jugendamt dürfen keine Einsicht ins gelbe Heft verlangen. Die Teilnahmekarte '
                'zeigt nur, dass Untersuchungen stattgefunden haben – ohne Ergebnisse.\n\n'
                'Sie ist eine Selbstauskunft und ersetzt nicht die abgestempelte Karte aus dem Heft.\n\n'
                'Masernschutz: ${VaccinationTexts.measlesCardNote}',
          ),
        ],
      ),
      body: AsyncGate(
        state: ref.watch(childDataProvider),
        child: ListView(
          padding: listPadding(context),
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: Brand.heftYellow,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Teilnahmekarte', style: t.textTheme.titleLarge?.copyWith(color: Colors.black)),
                        Text(
                          '${[child.firstName, child.lastName].where((s) => s.isNotEmpty).join(' ')} · geb. ${formatDate(child.birthDate)}',
                          style: t.textTheme.bodyMedium?.copyWith(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                  for (final e in schedule)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        e.status == ExamStatus.done ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                        color: e.status == ExamStatus.done
                            ? StatusStyle.of(ExamStatus.done, t.colorScheme).color
                            : t.colorScheme.outline,
                      ),
                      title: Text('${e.definition.title} · ${e.definition.periodLabel}'),
                      trailing: Text(e.progress.performedDate == null ? '–' : formatDate(e.progress.performedDate!)),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(Brand.exportFooter, style: t.textTheme.labelSmall, textAlign: TextAlign.right),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Zahnärztliche Untersuchungen (Z1–Z6) aufnehmen'),
              value: _dental,
              onChanged: (v) => setState(() => _dental = v),
            ),
            if (ref.watch(vaccinationsEnabledProvider))
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(VaccinationTexts.measlesSwitch),
                subtitle: const Text(VaccinationTexts.measlesSwitchHint),
                value: watchBool(ref, AppSettings.measlesOnCard),
                onChanged: (v) => writeBoolSetting(ref, AppSettings.measlesOnCard, value: v),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: const Icon(Icons.ios_share_rounded),
              label: const Text('Als PDF teilen'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Erstellt die vollständige Zusammenfassung und öffnet den Teilen-Dialog.
Future<void> shareHeftSummary(BuildContext context, WidgetRef ref) async {
  final child = ref.read(currentChildProvider);
  if (child == null) return;
  final bytes = await ref
      .read(heftSummaryExportProvider)
      .build(
        child: child,
        schedule: ref.read(scheduleProvider),
        withVaccinations: ref.read(vaccinationsEnabledProvider),
      );
  if (!context.mounted) return;
  final ok = await confirm(
    context,
    title: 'Gesundheitsdaten teilen?',
    message: 'Die PDF enthält alle eingetragenen Ergebnisse. Teile sie nur mit Menschen, denen du vertraust.',
    action: 'Teilen',
  );
  if (!ok || !context.mounted) return;
  try {
    await sharePdf(bytes, 'U-Heft_${child.firstName}.pdf', context: context);
    if (context.mounted) showSnack(context, 'PDF erstellt');
  } on Object {
    if (context.mounted) showSnack(context, 'Die PDF konnte nicht geteilt werden. Bitte versuche es noch einmal.');
  }
}
