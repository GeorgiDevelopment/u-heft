import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';
import 'package:uheft/features/notes/presentation/widgets/note_tile.dart';

/// „Hier können Sie Ihre Notizen eintragen“ – Fragen für den nächsten Termin.
class NotesScreen extends ConsumerStatefulWidget {
  const new({super.key, this.examId});

  final String? examId;

  @override
  ConsumerState<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends ConsumerState<NotesScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _add(String childId) async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    await ref.read(notesRepositoryProvider).add(childId, text, examId: widget.examId);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final child = ref.watch(currentChildProvider);
    if (child == null) return const SizedBox.shrink();
    final notes = ref.watch(notesProvider(child.id)).value ?? const <Note>[];
    final examTitle = widget.examId == null ? null : examById[widget.examId]?.title;
    final t = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(examTitle == null ? 'Meine Fragen' : 'Fragen zur $examTitle'),
        actions: const [
          InfoButton(
            title: 'Meine Fragen',
            text:
                'Notiere, was dir auffällt, damit du es beim Termin nicht vergisst. Haken setzen, wenn es geklärt '
                'ist; antippen, um den Text zu ändern; nach links wischen, um eine Frage zu löschen.',
          ),
        ],
      ),
      body: AsyncGate(
        state: ref.watch(childDataProvider),
        child: Column(
          children: [
            Expanded(
              child: notes.isEmpty
                  ? const EmptyState(
                      icon: Icons.question_answer_outlined,
                      title: 'Was möchtest du fragen?',
                      message: 'Ist dir etwas aufgefallen? Notiere es hier, damit du es beim Termin nicht vergisst.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(Gap.l),
                      children: [
                        for (final n in notes)
                          Dismissible(
                            key: ValueKey(n.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              color: t.colorScheme.errorContainer,
                              child: const Icon(Icons.delete_outline),
                            ),
                            onDismissed: (_) => ref.read(notesRepositoryProvider).remove(n.id),
                            child: NoteTile(n, subtitle: n.examId == null ? null : examById[n.examId]?.title),
                          ),
                      ],
                    ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.s, Gap.page, Gap.m),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(hintText: 'Neue Frage oder Beobachtung'),
                        onSubmitted: (_) => _add(child.id),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Hinzufügen',
                      onPressed: () => _add(child.id),
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
