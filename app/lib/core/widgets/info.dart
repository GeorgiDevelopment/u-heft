import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/widgets/app_sheet.dart';
import 'package:uheft/domain/catalog/glossary.dart';

/// Erklärungen stehen nicht dauerhaft auf dem Bildschirm, sondern hinter diesem (i).
class InfoButton extends StatelessWidget {
  const new({required this.title, required this.text, super.key});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Info: $title',
    visualDensity: VisualDensity.compact,
    icon: const Icon(Icons.info_outline_rounded, size: 20),
    onPressed: () => showInfoSheet(context, title: title, text: text),
  );
}

void showInfoSheet(BuildContext context, {required String title, required String text}) {
  final t = Theme.of(context);
  showAppSheet<void>(
    context,
    builder: (context) => AppSheetBody(
      header: Text(title, style: t.textTheme.titleLarge),
      child: Text(text, style: t.textTheme.bodyLarge),
    ),
  );
}

/// Fachbegriff mit (i) – Erklärung aus dem Glossar; ohne Eintrag unsichtbar.
class GlossaryButton extends StatelessWidget {
  const new(this.glossaryKey, {super.key});

  final String glossaryKey;

  @override
  Widget build(BuildContext context) {
    final entry = glossary[glossaryKey];
    return entry == null ? const SizedBox.shrink() : InfoButton(title: entry.term, text: entry.explanation);
  }
}

void showGlossary(BuildContext context, String key) {
  final entry = glossary[key];
  if (entry != null) showInfoSheet(context, title: entry.term, text: entry.explanation);
}
