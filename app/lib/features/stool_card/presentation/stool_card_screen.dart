import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/stool_card/data/stool_repository.dart';

/// Anzahl der Farbfelder auf der Stuhlfarbkarte im Heft.
const _fieldCount = 7;

/// Tagebuch zur Stuhlfarbkarte: Eltern vergleichen mit der gedruckten Karte im Heft und halten die Nummer des
/// passenden Felds fest. Die App zeigt bewusst keine Farben zum Vergleich und bewertet die Eingabe nicht – Bildschirme
/// geben Farben nicht verlässlich wieder, und eine Bewertung wäre eine Diagnosehilfe (MDR).
class StoolCardScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _record(BuildContext context, WidgetRef ref, String childId, int index) async {
    await ref.read(stoolRepositoryProvider).add(childId, ref.read(todayProvider), index);
    if (!context.mounted) return;
    showSnack(context, 'Beobachtung gespeichert – Feld $index.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    final t = Theme.of(context);
    final state = ref.watch(stoolProvider(child.id));
    final log = state.value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stuhlfarbkarte'),
        actions: const [
          InfoButton(
            title: 'Stuhlfarbkarte',
            text:
                'Im gelben Heft findest du eine Farbkarte. Halte sie in den ersten Lebenswochen bei Tageslicht neben '
                'die Windel und tippe hier die Nummer des Felds, das am besten passt. So hast du deine Beobachtungen '
                'beisammen und kannst sie in der Praxis zeigen.\n\n'
                'Die App zeigt keine Farben und bewertet deine Eingabe nicht. Was bei welchem Feld zu tun ist, steht '
                'auf der Karte im Heft.',
          ),
        ],
      ),
      body: AsyncGate(
        state: state,
        child: ListView(
          padding: listPadding(context, top: 0),
          children: [
            const SectionTitle('Welches Feld der Karte im Heft passt?'),
            AppCard(
              child: Row(
                children: [
                  for (var i = 1; i <= _fieldCount; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: Gap.xs / 2),
                        child: Semantics(
                          button: true,
                          label: 'Feld $i',
                          child: InkWell(
                            borderRadius: AppRadius.small,
                            onTap: () => _record(context, ref, child.id, i),
                            child: AspectRatio(aspectRatio: 1, child: _Field(i, size: double.infinity)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SectionTitle('Meine Beobachtungen'),
            if (log.isEmpty)
              Text('Noch nichts eingetragen.', style: t.muted)
            else
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final s in log)
                      ListTile(
                        leading: _Field(s.colorIndex, size: 36),
                        title: Text(formatDate(s.date)),
                        subtitle: Text('Feld ${s.colorIndex}'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _edit(context, ref, child, s),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Eintrag antippen: Datum oder Feld ändern, löschen.
  Future<void> _edit(BuildContext context, WidgetRef ref, Child child, StoolObservation s) async {
    var date = s.date;
    var field = s.colorIndex;
    final repo = ref.read(stoolRepositoryProvider);
    await showAppSheet<void>(
      context,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => AppSheetBody(
          header: Text('Beobachtung', style: Theme.of(context).textTheme.titleLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PickerField.date(
                label: 'Datum',
                value: date,
                onTap: () async {
                  final d = await pickDate(context, ref, initial: date, first: child.birthDate, past: true);
                  if (d != null) setState(() => date = d);
                },
              ),
              const SizedBox(height: Gap.l),
              Wrap(
                spacing: Gap.s,
                runSpacing: Gap.s,
                children: [
                  for (var i = 1; i <= _fieldCount; i++)
                    Semantics(
                      button: true,
                      selected: i == field,
                      label: 'Feld $i',
                      child: InkWell(
                        borderRadius: AppRadius.small,
                        onTap: () => setState(() => field = i),
                        child: _Field(i, size: 40, selected: i == field),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Gap.l),
              FilledButton(
                onPressed: () async {
                  await repo.update(s, date: date, colorIndex: field);
                  if (sheet.mounted) Navigator.pop(sheet);
                },
                child: const Text('Speichern'),
              ),
              TextButton(
                onPressed: () async {
                  await repo.remove(s.id);
                  if (sheet.mounted) Navigator.pop(sheet);
                },
                child: const Text('Eintrag löschen'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Neutrales Feld mit der Nummer aus der Karte im Heft – bewusst ohne Farbe.
class _Field extends StatelessWidget {
  const new(this.index, {required this.size, this.selected = false});

  final int index;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? t.colorScheme.primaryContainer : t.colorScheme.surfaceContainerHighest,
        borderRadius: AppRadius.small,
        border: selected ? Border.all(color: t.colorScheme.primary, width: 3) : null,
      ),
      child: Text(
        '$index',
        style: t.textTheme.titleMedium?.copyWith(
          color: selected ? t.colorScheme.onPrimaryContainer : t.colorScheme.onSurface,
        ),
      ),
    );
  }
}
