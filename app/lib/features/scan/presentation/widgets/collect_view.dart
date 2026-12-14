import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';

/// Sammlung der aufgenommenen Seiten vor der Texterkennung.
class CollectView extends StatelessWidget {
  const new({
    required this.pages,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
    required this.onDone,
    super.key,
  });

  final List<String> pages;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final ValueChanged<int> onRemove;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.7,
            ),
            itemCount: pages.length,
            itemBuilder: (context, i) => Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: AppRadius.small,
                  child: Image.file(File(pages[i]), fit: BoxFit.cover, cacheWidth: 300),
                ),
                Positioned(
                  left: 6,
                  bottom: 6,
                  child: CircleAvatar(
                    radius: 13,
                    backgroundColor: t.colorScheme.primary,
                    child: Text('${i + 1}', style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onPrimary)),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton.filledTonal(
                    tooltip: 'Seite ${i + 1} entfernen',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => onRemove(i),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCamera,
                        icon: const Icon(Icons.add_a_photo_outlined),
                        label: const Text('Weitere Seite'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onGallery,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Aus Fotos'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: onDone,
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: Text(
                    pages.length == 1 ? 'Fertig – Seite erkennen' : 'Fertig – ${pages.length} Seiten erkennen',
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
