import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/features/notes/data/notes_repository.dart';

/// Eine Frage: Haken = erledigt, Antippen = Text bearbeiten.
class NoteTile extends ConsumerWidget {
  const new(this.note, {super.key, this.subtitle});

  final Note note;
  final String? subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context);
    final repo = ref.read(notesRepositoryProvider);
    return ListTile(
      leading: Checkbox(
        value: note.done,
        onChanged: (v) => repo.setDone(note, done: v ?? false),
      ),
      title: Text(
        note.body,
        style: note.done ? t.textTheme.bodyLarge?.copyWith(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      onTap: () async {
        final body = await editText(context, title: 'Frage bearbeiten', initial: note.body);
        if (body != null) await repo.updateBody(note, body);
      },
    );
  }
}
