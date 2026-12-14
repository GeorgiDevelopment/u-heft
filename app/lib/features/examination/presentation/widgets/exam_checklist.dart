import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/catalog/catalog_types.dart';
import 'package:uheft/domain/time/format.dart';

bool isCheckable(ItemKind k) =>
    k == ItemKind.flag || k == ItemKind.abnormality || k == ItemKind.milestoneNotMet || k == ItemKind.adviceTopic;

/// Eigene, einheitliche Anleitung je Abschnitt statt der Heft-Anweisung. Entwicklungsschritte stehen im Heft nur
/// angekreuzt, wenn sie NICHT erfüllt sind – in der App hakt man ab, was das Kind kann.
String? checklistHint(FormSection s) => switch (s.items.map((i) => i.kind).where(isCheckable).firstOrNull) {
  ItemKind.flag => 'Zutreffendes antippen',
  ItemKind.abnormality => 'Nur Auffälligkeiten antippen',
  ItemKind.milestoneNotMet => 'Abhaken, was dein Kind schon kann',
  ItemKind.adviceTopic => 'Besprochene Themen antippen',
  _ => null,
};

/// „Im Heft angekreuzt“: Suche, gewählte Punkte als Chips und alle Abschnitte
/// des Formular-Katalogs. Ändert [values] direkt und meldet jede Änderung über
/// [onChanged].
class ExamChecklist extends ConsumerStatefulWidget {
  const new({
    required this.sections,
    required this.values,
    required this.onChanged,
    required this.firstDate,
    super.key,
  });

  final List<FormSection> sections;
  final Map<String, Object?> values;
  final VoidCallback onChanged;

  /// Frühestes wählbares Datum (Geburtstag).
  final DateTime firstDate;

  @override
  ConsumerState<ExamChecklist> createState() => _ExamChecklistState();
}

class _ExamChecklistState extends ConsumerState<ExamChecklist> {
  final _search = TextEditingController();

  Map<String, Object?> get _values => widget.values;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _set(String id, Object? value) {
    setState(() => value == null ? _values.remove(id) : _values[id] = value);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final all = [
      for (final s in widget.sections)
        for (final g in s.groups)
          for (final i in g.items) (s, g, i),
    ];
    final selected = all.where((x) => isCheckable(x.$3.kind) && _values[x.$3.id] == true).toList();
    final matches = query.length < 2
        ? const <(FormSection, FormGroup, FormItem)>[]
        : all
              .where(
                (x) =>
                    isCheckable(x.$3.kind) &&
                    (x.$3.label.toLowerCase().contains(query) ||
                        x.$2.title.toLowerCase().contains(query) ||
                        (x.$3.hint ?? '').toLowerCase().contains(query)),
              )
              .take(12)
              .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle(
          'Im Heft angekreuzt',
          trailing: InfoButton(
            title: 'Im Heft angekreuzt',
            text:
                'Im Heft wird meist nur angekreuzt, was auffällig ist. Übernimm hier nur die Kreuze, die du im Heft '
                'siehst. Entwicklungsschritte sind dort nur angekreuzt, wenn etwas noch nicht klappt – hier sind '
                'sie schon abgehakt: Entferne den Haken bei jedem Schritt, der im Heft angekreuzt ist.',
          ),
        ),
        TextField(
          controller: _search,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Punkt suchen, z. B. „Hüfte“'),
        ),
        for (final (s, g, i) in matches)
          _checkTile(i, subtitle: [s.title, if (g.title.isNotEmpty) g.title].join(' · '), dense: false),
        if (selected.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (_, _, i) in selected)
                InputChip(
                  label: Text(i.kind == ItemKind.milestoneNotMet ? 'Noch nicht: ${i.label}' : i.label),
                  onDeleted: () => _set(i.id, null),
                ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        for (final s in widget.sections) _sectionTile(s),
      ],
    );
  }

  Widget _sectionTile(FormSection s) {
    final t = Theme.of(context);
    final count = s.items.where((i) => _values.containsKey(i.id)).length;
    return Card(
      margin: const EdgeInsets.only(top: Gap.s),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        title: Text(s.title, style: t.textTheme.titleMedium),
        subtitle: Text(
          count == 0
              ? (checklistHint(s) ?? '')
              : s.kind == SectionKind.development
              ? '$count noch nicht erreicht'
              : '$count eingetragen',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
        children: [
          for (final g in s.groups) ...[
            if (g.title.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(g.title, style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
                ),
              ),
            for (final i in g.items) _itemInput(i),
          ],
        ],
      ),
    );
  }

  Widget _itemInput(FormItem i) {
    final trailing = i.glossaryKey == null ? null : GlossaryButton(i.glossaryKey!);
    switch (i.kind) {
      case ItemKind.flag:
      case ItemKind.abnormality:
      case ItemKind.milestoneNotMet:
      case ItemKind.adviceTopic:
        return _checkTile(i, subtitle: i.hint, secondary: trailing);
      case ItemKind.choice:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(i.label)),
                  ?trailing,
                ],
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                children: [
                  for (final o in i.options)
                    ChoiceChip(
                      label: Text(o),
                      selected: _values[i.id] == o,
                      onSelected: (sel) => _set(i.id, sel ? o : null),
                    ),
                ],
              ),
            ],
          ),
        );
      case ItemKind.text:
      case ItemKind.number:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: TextFormField(
            initialValue: _values[i.id]?.toString(),
            keyboardType: i.kind == ItemKind.number
                ? const TextInputType.numberWithOptions(decimal: true, signed: true)
                : null,
            maxLines: i.kind == ItemKind.text ? null : 1,
            decoration: InputDecoration(labelText: i.label, suffixText: i.unit, suffixIcon: trailing),
            onChanged: (v) {
              if (v.trim().isEmpty) return _set(i.id, null);
              if (i.kind == ItemKind.text) return _set(i.id, v);
              final n = parseGermanNumber(v);
              if (n != null) _set(i.id, n == n.roundToDouble() ? n.round() : n);
            },
          ),
        );
      case ItemKind.date:
        final current = _values[i.id] is String ? DateTime.tryParse(_values[i.id]! as String) : null;
        return ListTile(
          dense: true,
          title: Text(i.label),
          subtitle: Text(current == null ? 'nicht eingetragen' : formatDate(current)),
          trailing: const Icon(Icons.event),
          onTap: () async {
            final d = await pickDate(context, ref, initial: current, first: widget.firstDate);
            if (d != null) _set(i.id, d.toIso8601String().substring(0, 10));
          },
          onLongPress: () => _set(i.id, null),
        );
    }
  }

  /// Ankreuz-Zeile. Entwicklungsschritte umgekehrt: Haken = erreicht; gespeichert wird weiter `true` = nicht erreicht.
  Widget _checkTile(FormItem i, {String? subtitle, Widget? secondary, bool dense = true}) {
    final marked = _values[i.id] == true;
    final milestone = i.kind == ItemKind.milestoneNotMet;
    return CheckboxListTile(
      dense: dense,
      contentPadding: dense ? null : EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: milestone ? !marked : marked,
      title: Text(i.label),
      subtitle: milestone && marked
          ? Row(
              children: [
                const Icon(Icons.hourglass_bottom_rounded, size: 16),
                const SizedBox(width: Gap.xs),
                Expanded(child: Text(['Noch nicht erreicht', ?subtitle].join(' · '))),
              ],
            )
          : subtitle == null
          ? null
          : Text(subtitle),
      secondary: secondary,
      onChanged: (v) => _set(i.id, (milestone ? v != true : v == true) ? true : null),
    );
  }
}
