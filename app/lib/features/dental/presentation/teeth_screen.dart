import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/dental/data/teeth_repository.dart';

/// Milchzähne nach FDI. Bewusst ohne übliches Durchbruchsalter: Die App vergleicht nichts mit Normwerten
/// (kein Medizinprodukt).
class ToothInfo {
  const new(this.fdi, this.name);

  final int fdi;
  final String name;
}

const _names = {
  1: 'mittlerer Schneidezahn',
  2: 'seitlicher Schneidezahn',
  3: 'Eckzahn',
  4: 'erster Backenzahn',
  5: 'zweiter Backenzahn',
};

ToothInfo toothInfo(int fdi) => ToothInfo(fdi, _names[fdi % 10]!);

/// Anordnung aus Sicht der Betrachtenden: rechte Kieferseite des Kindes links.
const upperRow = [55, 54, 53, 52, 51, 61, 62, 63, 64, 65];
const lowerRow = [85, 84, 83, 82, 81, 71, 72, 73, 74, 75];

class TeethScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    final state = ref.watch(teethProvider(child.id));
    final teeth = {for (final t in state.value ?? const <Tooth>[]) t.fdi: t};
    final t = Theme.of(context);
    final first = teeth.values
        .where((x) => x.eruptedDate != null)
        .map((x) => x.eruptedDate!)
        .fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zähne'),
        actions: const [
          InfoButton(
            title: 'Zähne',
            text:
                'Tippe auf einen Zahn, sobald er durchgebrochen ist. Ein bereits eingetragener Zahn lässt sich '
                'ebenso antippen, um das Datum zu ändern oder ihn zu entfernen.\n\n'
                'Die App hält nur fest, was du einträgst, und bewertet nichts.',
          ),
        ],
      ),
      body: AsyncGate(
        state: state,
        child: ListView(
          padding: listPadding(context, top: 0),
          children: [
            const SectionTitle('Welche Zähne sind da?'),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: Gap.l, horizontal: Gap.s),
              child: Column(
                children: [
                  Text('oben', style: t.textTheme.labelMedium),
                  const SizedBox(height: 8),
                  _Row(fdis: upperRow, teeth: teeth, child: child),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Text('rechts', style: t.textTheme.labelSmall),
                        const Expanded(child: Divider(indent: 8, endIndent: 8)),
                        Text('links', style: t.textTheme.labelSmall),
                      ],
                    ),
                  ),
                  _Row(fdis: lowerRow, teeth: teeth, child: child),
                  const SizedBox(height: 8),
                  Text('unten', style: t.textTheme.labelMedium),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ValueTile(
                    label: 'Durchgebrochen',
                    value: '${teeth.values.where((x) => x.eruptedDate != null).length} von 20',
                  ),
                ),
                if (first != null)
                  Expanded(
                    child: ValueTile(
                      label: 'Erster Zahn',
                      value: ageLabel(child.birthDate, first),
                      caption: formatDate(first),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const new({required this.fdis, required this.teeth, required this.child});

  final List<int> fdis;
  final Map<int, Tooth> teeth;
  final Child child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final fdi in fdis)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Builder(
                builder: (context) {
                  final erupted = teeth[fdi]?.eruptedDate != null;
                  final info = toothInfo(fdi);
                  return Semantics(
                    button: true,
                    toggled: erupted,
                    label: 'Zahn $fdi, ${info.name}',
                    child: InkWell(
                      borderRadius: AppRadius.small,
                      onTap: () => _edit(context, ref, fdi, teeth[fdi]?.eruptedDate),
                      child: Column(
                        children: [
                          AspectRatio(
                            aspectRatio: fdi % 10 >= 4 ? 0.85 : 0.65,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: erupted ? scheme.primary : scheme.surface,
                                border: Border.all(color: erupted ? scheme.primary : scheme.outline, width: 1.5),
                                borderRadius: AppRadius.small,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(child: Text('$fdi', style: Theme.of(context).textTheme.labelSmall)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  /// Neuer Zahn: Datum wählen. Eingetragener Zahn: Datum ändern oder entfernen.
  Future<void> _edit(BuildContext context, WidgetRef ref, int fdi, DateTime? erupted) async {
    final repo = ref.read(teethRepositoryProvider);
    final name = '${toothInfo(fdi).name} ($fdi)';
    Future<void> pick() async {
      final date = await pickDate(
        context,
        ref,
        initial: erupted,
        first: child.birthDate,
        past: true,
        help: '$name durchgebrochen am',
      );
      if (date != null) await repo.setErupted(child.id, fdi, date);
    }

    if (erupted == null) return await pick();
    final remove = await showAppSheet<bool>(
      context,
      builder: (sheet) => AppSheetBody(
        edgeToEdge: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(name), subtitle: Text('Durchgebrochen am ${formatDate(erupted)}')),
            ListTile(
              leading: const Icon(Icons.event_rounded),
              title: const Text('Datum ändern'),
              onTap: () => Navigator.pop(sheet, false),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Eintrag entfernen'),
              onTap: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      ),
    );
    if (remove == null || !context.mounted) return;
    remove ? await repo.setErupted(child.id, fdi, null) : await pick();
  }
}
