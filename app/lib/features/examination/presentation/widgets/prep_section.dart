import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';
import 'package:uheft/features/notes/presentation/widgets/note_tile.dart';

class PrepSection extends ConsumerWidget {
  const new({required this.child, required this.def, super.key});

  final Child child;
  final ExamDefinition def;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final notes = (ref.watch(notesProvider(child.id)).value ?? const <Note>[])
        .where((n) => n.examId == def.id)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          'Worum geht es?',
          trailing: def.tip == null ? null : InfoButton(title: 'Tipp', text: def.tip!),
        ),
        Text(def.summary, style: t.textTheme.bodyLarge),
        const SectionTitle('Darauf wird geachtet'),
        for (final f in def.focus)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 20, color: t.colorScheme.primary),
                const SizedBox(width: Gap.m),
                Expanded(child: Text(f, style: t.textTheme.bodyLarge)),
              ],
            ),
          ),
        SectionTitle(
          'Meine Fragen',
          trailing: TextButton.icon(
            onPressed: () => context.push(Routes.notes(examId: def.id)),
            icon: const Icon(Icons.add),
            label: const Text('Notieren'),
          ),
        ),
        if (notes.isEmpty)
          Text('Noch keine Fragen notiert.', style: t.muted)
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(children: [for (final n in notes) NoteTile(n)]),
          ),
      ],
    );
  }
}
