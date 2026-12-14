import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';

/// Einstieg: Kamera oder Fotos, mit kurzen Tipps.
class ScanStartView extends StatelessWidget {
  const new({
    required this.onboarding,
    required this.examTitle,
    required this.onCamera,
    required this.onGallery,
    super.key,
  });

  final bool onboarding;
  final String? examTitle;
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return ListView(
      padding: listPadding(context, top: Gap.xl),
      children: [
        Icon(Icons.document_scanner_rounded, size: 72, color: t.colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          onboarding
              ? 'Deckblatt scannen'
              : (examTitle == null ? 'Seiten aus dem gelben Heft' : 'Seiten der $examTitle'),
          style: t.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          onboarding
              ? 'Fotografiere die Vorderseite des Hefts. Name und Geburtstag werden übernommen.'
              : 'Am besten eignen sich die Seiten „Ergebnisse“. Die App erkennt die Untersuchung und liest Gewicht, Größe, '
                    'Kopfumfang und Datum – du prüfst alles, bevor es gespeichert wird.',
          style: t.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: onCamera,
          icon: const Icon(Icons.photo_camera_rounded),
          label: const Text('Mit der Kamera scannen'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onGallery,
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Aus Fotos wählen'),
        ),
        const SizedBox(height: 32),
        for (final (icon, text) in const [
          (Icons.light_mode_outlined, 'Gutes Licht, Heft flach hinlegen'),
          (Icons.crop_free_rounded, 'Ganze Seite ins Bild'),
          (Icons.lock_outline_rounded, 'Bilder werden verschlüsselt gespeichert, nie hochgeladen'),
        ])
          ListTile(leading: Icon(icon), title: Text(text), dense: true),
      ],
    );
  }
}
