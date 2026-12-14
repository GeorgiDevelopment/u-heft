import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';

class OnboardingScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(alignment: Alignment.centerLeft, child: AppLogo(height: 124)),
                  const SizedBox(height: 32),
                  Text('Willkommen bei ${Brand.appName}', style: t.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(Brand.tagline, style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 28),
                  const _Benefit(
                    icon: Icons.event_available_rounded,
                    text: 'Alle U- und Zahnarzt-Termine automatisch berechnet',
                  ),
                  const _Benefit(icon: Icons.document_scanner_rounded, text: 'Gelbes Heft einfach abfotografieren'),
                  const _Benefit(icon: Icons.show_chart_rounded, text: 'Größe, Gewicht und Kopfumfang als Kurve'),
                  const _Benefit(
                    icon: Icons.lock_rounded,
                    text: 'Verschlüsselt nur auf deinem Gerät – ohne Konto, ohne Werbung',
                  ),
                  const SizedBox(height: 32),
                  FilledButton.icon(
                    onPressed: () => context.push(Routes.childNew),
                    icon: const Icon(Icons.child_care_rounded),
                    label: const Text('Kind anlegen'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => context.push(Routes.scan(onboarding: true)),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Deckblatt des Hefts scannen'),
                  ),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: () => context.push(Routes.restore),
                    icon: const Icon(Icons.settings_backup_restore_rounded),
                    label: const Text('Aus Sicherung wiederherstellen'),
                  ),
                  TextButton.icon(
                    onPressed: () => context.push(Routes.familySync),
                    icon: const Icon(Icons.family_restroom_rounded),
                    label: const Text('Vom Handy des anderen Elternteils übernehmen'),
                  ),
                  const SizedBox(height: 24),
                  Text(Brand.madeBy, textAlign: TextAlign.center, style: t.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: AppRadius.control),
            child: Icon(icon, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
        ],
      ),
    );
  }
}
