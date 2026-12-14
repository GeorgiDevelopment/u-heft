import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/examination/application/quick_result.dart';

/// „Wie war die U4?“ – Ergebnis mit einem Tipp, ohne das ganze Formular.
/// [date]: Tag der Untersuchung (Termin bzw. heute).
class QuickResultBar extends ConsumerStatefulWidget {
  const new({
    required this.child,
    required this.def,
    required this.date,
    super.key,
    this.onColor,
    this.confirmPlanned = false,
  });

  final Child child;
  final ExamDefinition def;
  final DateTime date;

  /// Textfarbe auf farbigem Grund (z. B. in der Karte „Nächster Termin“).
  final Color? onColor;

  /// Termin ist vorbei: fragt „Am … stattgefunden?“, das Datum muss nur noch bestätigt werden.
  final bool confirmPlanned;

  @override
  ConsumerState<QuickResultBar> createState() => _QuickResultBarState();
}

class _QuickResultBarState extends ConsumerState<QuickResultBar> {
  late DateTime _date = widget.date;

  ExamDefinition get def => widget.def;

  @override
  void didUpdateWidget(QuickResultBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Termin wurde verschoben – das Datum folgt ihm.
    if (oldWidget.date != widget.date) _date = widget.date;
  }

  Future<void> _pickDate() async {
    final d = await pickDate(
      context,
      ref,
      initial: _date,
      first: widget.child.birthDate,
      past: true,
      help: '${def.title}: durchgeführt am',
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save({bool? noFindings, String? text}) async {
    final quick = ref.read(quickResultProvider);
    final previous = await quick.call(
      childId: widget.child.id,
      def: def,
      date: _date,
      noFindings: noFindings,
      findingsText: text,
    );
    if (!mounted) return;
    showSnack(
      context,
      '${def.title} am ${formatDate(_date)} durchgeführt',
      action: SnackBarAction(label: 'Rückgängig', onPressed: () => quick.undo(previous)),
    );
  }

  Future<void> _withFindings() async {
    final result = await showAppSheet<_FindingsResult>(context, builder: (_) => _FindingsSheet(title: def.title));
    if (result == null || !mounted) return;
    final router = GoRouter.of(context);
    await _save(noFindings: false, text: result.text);
    if (result.openForm) await router.push(Routes.examEdit(def.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final onColor = widget.onColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          children: [
            Text(
              widget.confirmPlanned ? 'Am ${formatDate(_date)} stattgefunden?' : 'Wie war ${def.article} ${def.title}?',
              style: t.textTheme.titleSmall?.copyWith(color: onColor),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: onColor, visualDensity: VisualDensity.compact),
              onPressed: _pickDate,
              icon: const Icon(Icons.edit_calendar_rounded, size: 18),
              label: Text(widget.confirmPlanned ? 'Anderer Tag' : 'am ${formatDate(_date)}'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (def.hasOverallResult)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _save(noFindings: true),
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('Keine Auffälligkeiten'),
              ),
              OutlinedButton.icon(
                style: onColor == null ? null : OutlinedButton.styleFrom(foregroundColor: onColor),
                onPressed: _withFindings,
                icon: const Icon(Icons.visibility_rounded),
                label: const Text('Auffälligkeiten'),
              ),
            ],
          )
        else
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text('Durchgeführt'),
            ),
          ),
      ],
    );
  }
}

typedef _FindingsResult = ({String text, bool openForm});

class _FindingsSheet extends StatefulWidget {
  const new({required this.title});

  final String title;

  @override
  State<_FindingsSheet> createState() => _FindingsSheetState();
}

class _FindingsSheetState extends State<_FindingsSheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSheetBody(
    header: Text('${widget.title}: Auffälligkeiten', style: Theme.of(context).textTheme.titleLarge),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _text,
          autofocus: true,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Was wurde notiert? (optional)'),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => Navigator.pop(context, (text: _text.text, openForm: false)),
          child: const Text('Speichern'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, (text: _text.text, openForm: true)),
          child: const Text('Speichern und alles eintragen'),
        ),
      ],
    ),
  );
}
