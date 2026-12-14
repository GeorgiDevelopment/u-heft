import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/features/sync/application/sync_providers.dart';

/// Abschnitt „Familien-Sync“ in den Einstellungen.
class SyncSettingsSection extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peers = ref.watch(peersProvider).value ?? const [];
    final nearby = ref.watch(syncStateProvider).value?.nearby ?? const {};
    final subtitle = switch (peers.length) {
      0 => 'Zweites Handy per QR-Code koppeln',
      1 => 'Gekoppelt mit ${peers.single.name}',
      final n => 'Gekoppelt mit $n Handys',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Familien-Sync'),
        AppCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: const Icon(Icons.family_restroom_rounded),
            title: const Text('Mit dem anderen Elternteil teilen'),
            subtitle: Text(subtitle),
            trailing: peers.isEmpty
                ? const Icon(Icons.chevron_right_rounded)
                : StatusPill(
                    label: nearby.isEmpty ? 'Gekoppelt' : 'In der Nähe',
                    icon: nearby.isEmpty ? Icons.link_rounded : Icons.wifi_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            onTap: () => context.push(Routes.familySync),
          ),
        ),
      ],
    );
  }
}
