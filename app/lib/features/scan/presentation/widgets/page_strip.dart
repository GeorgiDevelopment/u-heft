import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/features/scan/presentation/widgets/scanned_page.dart';

/// Miniaturen aller Seiten mit Status – zum Springen zwischen den Seiten.
class PageStrip extends StatelessWidget {
  const new({required this.pages, required this.index, required this.onTap, super.key});

  final List<ScannedPage> pages;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 76,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        itemCount: pages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final p = pages[i];
          final (icon, color, label) = p.saved
              ? (Icons.check_circle_rounded, scheme.primary, 'gespeichert')
              : p.skipped
              ? (Icons.remove_circle_outline_rounded, scheme.outline, 'übersprungen')
              : p.examId != null && p.type.confidence >= 0.6
              ? (Icons.auto_awesome_rounded, scheme.tertiary, 'erkannt')
              : (Icons.help_rounded, scheme.error, 'bitte prüfen');
          final title = p.examId == null ? null : examById[p.examId]?.title;
          return Semantics(
            button: true,
            label: 'Seite ${i + 1}${title == null ? '' : ', $title'}, $label',
            child: InkWell(
              borderRadius: AppRadius.small,
              onTap: () => onTap(i),
              child: Container(
                width: 52,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.small,
                  border: Border.all(
                    color: i == index ? scheme.primary : scheme.outlineVariant,
                    width: i == index ? 3 : 1,
                  ),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (!p.saved)
                      ClipRRect(
                        borderRadius: AppRadius.small,
                        child: Image.file(File(p.path), fit: BoxFit.cover, cacheWidth: 120),
                      ),
                    if (title != null)
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(color: scheme.surface, borderRadius: AppRadius.small),
                          child: Text(title, style: Theme.of(context).textTheme.labelSmall),
                        ),
                      ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: Container(
                        decoration: BoxDecoration(color: scheme.surface, shape: BoxShape.circle),
                        child: Icon(icon, size: 18, color: color),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
