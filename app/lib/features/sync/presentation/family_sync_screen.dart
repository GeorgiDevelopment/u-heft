import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/features/children/data/children_repository.dart';
import 'package:uheft/features/sync/application/sync_providers.dart';
import 'package:uheft/features/sync/data/peers_repository.dart';
import 'package:uheft/features/sync/data/qr_reader.dart';
import 'package:uheft/features/sync/presentation/family_join_screen.dart';
import 'package:uheft/features/sync/presentation/widgets/sync_status_pill.dart';

const _info =
    'Mit dem Familien-Sync arbeitet ihr zu zweit am selben U-Heft. Es gibt keinen Server und kein Konto: Die Handys '
    'gleichen sich direkt ab, verschlüsselt, sobald beide im selben WLAN sind (oder eins den Hotspot des anderen '
    'nutzt).\n\nAbgeglichen wird nur, solange U-Heft auf beiden Handys geöffnet ist – im Hintergrund nicht. Was '
    'du in der Zwischenzeit einträgst, geht nicht verloren: Es kommt beim nächsten Mal mit, wenn beide die App '
    'offen haben.\n\nGekoppelt wird einmal per QR-Code. Entfernst du ein Handy, bekommt es keine '
    'neuen Daten mehr; was schon darauf ist, bleibt dort.';

/// Name dieses Handys für die Kopplung: einmal fragen, dann merken.
Future<String?> askDeviceName(BuildContext context, WidgetRef ref) async {
  final engine = ref.read(syncEngineProvider);
  final saved = await engine.deviceName();
  if (!context.mounted) return null;
  final name = await editText(
    context,
    title: 'Name dieses Handys',
    initial: saved ?? (Platform.isIOS ? 'iPhone' : 'Android-Handy'),
    hint: 'So sieht es das andere Handy, z. B. „Handy Mama“.',
  );
  if (name == null || name.trim().isEmpty) return null;
  await engine.setDeviceName(name.trim());
  return name.trim();
}

/// Familien-Sync einrichten und verwalten.
class FamilySyncScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FamilySyncScreen> createState() => _FamilySyncScreenState();
}

class _FamilySyncScreenState extends ConsumerState<FamilySyncScreen> {
  Future<void> _scan({bool fromGallery = false}) async {
    final hasChildren = (ref.read(childrenProvider).value ?? const []).isNotEmpty;
    if (hasChildren &&
        !await confirm(
          context,
          title: 'Daten zusammenführen?',
          message:
              'Die Einträge auf diesem Handy kommen zu denen des anderen Handys dazu. Ein Kind, das auf beiden '
              'angelegt ist, steht danach doppelt da.',
          action: 'Weiter',
          icon: Icons.merge_rounded,
        )) {
      return;
    }
    if (!mounted) return;
    final name = await askDeviceName(context, ref);
    if (name == null || !mounted) return;
    final text = await ref.read(qrReaderProvider).scan(fromGallery: fromGallery);
    if (text == null || !mounted) return;
    if (text.isEmpty) {
      showSnack(context, 'Im Foto war kein QR-Code zu erkennen. Bitte noch einmal, etwas näher.');
      return;
    }
    await context.push(Routes.familyJoin, extra: JoinArgs(text, name));
  }

  Future<void> _remove(Peer peer) async {
    final ok = await confirm(
      context,
      title: '„${peer.name}“ entfernen?',
      message: 'Das Handy bekommt danach keine neuen Daten mehr. Was schon darauf ist, bleibt dort.',
      action: 'Entfernen',
      icon: Icons.link_off_rounded,
    );
    if (ok) await ref.read(syncEngineProvider).removePeer(peer.id);
  }

  Future<void> _leave() async {
    final ok = await confirm(
      context,
      title: 'Sync auf diesem Handy beenden?',
      message: 'Alle Kopplungen werden gelöscht. Die Daten bleiben auf diesem Handy.',
      action: 'Beenden',
    );
    if (ok) {
      await ref.read(syncEngineProvider).leave();
      ref.invalidate(peersProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final peersState = ref.watch(peersProvider);
    final peers = peersState.value ?? const [];
    final state = ref.watch(syncStateProvider).value;
    final engine = ref.read(syncEngineProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Familien-Sync'),
        actions: [
          if (peers.isNotEmpty) ...[
            IconButton(
              tooltip: 'Jetzt abgleichen',
              onPressed: (state?.syncing.isNotEmpty ?? false) ? null : engine.syncAll,
              icon: const Icon(Icons.sync_rounded),
            ),
            IconButton(
              tooltip: 'Handy hinzufügen',
              onPressed: () => context.push(Routes.familyInvite),
              icon: const Icon(Icons.qr_code_rounded),
            ),
          ],
          const InfoButton(title: 'Familien-Sync', text: _info),
        ],
      ),
      body: AsyncGate(
        state: peersState,
        child: ListView(
          padding: listPadding(context),
          children: [
            if (state?.problem == 'update')
              const AppCard(
                tone: CardTone.warning,
                child: Text('Die Apps haben verschiedene Versionen. Bitte auf beiden Handys U-Heft aktualisieren.'),
              ),
            if (peers.isEmpty)
              _SetUp(
                onShow: () => context.push(Routes.familyInvite),
                onScan: _scan,
                onScanGallery: kDebugMode ? () => _scan(fromGallery: true) : null,
              )
            else ...[
              const SectionTitle('Gekoppelte Handys'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final p in peers)
                      ListTile(
                        leading: const Icon(Icons.smartphone_rounded),
                        title: Text(p.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.lastSyncAt == null
                                  ? 'Noch nicht abgeglichen'
                                  : 'Abgeglichen am ${formatDateTime(p.lastSyncAt!.toLocal())}',
                            ),
                            const SizedBox(height: Gap.xs),
                            PeerStatusPill(
                              nearby: state?.nearby.contains(p.id) ?? false,
                              syncing: state?.syncing.contains(p.id) ?? false,
                            ),
                            if (!(state?.nearby.contains(p.id) ?? false) && !(state?.syncing.contains(p.id) ?? false))
                              Padding(
                                padding: const EdgeInsets.only(top: Gap.xs),
                                child: Text(
                                  'Abgleich nur, wenn U-Heft auf beiden Handys geöffnet ist.',
                                  style: Theme.of(context).muted,
                                ),
                              ),
                          ],
                        ),
                        onTap: () => _remove(p),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.l),
              TextButton(onPressed: _leave, child: const Text('Sync auf diesem Handy beenden')),
            ],
          ],
        ),
      ),
    );
  }
}

class _SetUp extends StatelessWidget {
  const new({required this.onShow, required this.onScan, this.onScanGallery});

  final VoidCallback onShow;
  final VoidCallback onScan;

  /// Nur Debug-Builds: Simulatoren haben keine Kamera.
  final VoidCallback? onScanGallery;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Zu zweit am selben U-Heft', style: t.textTheme.titleMedium),
          const SizedBox(height: Gap.xs),
          Text(
            'Beide Handys ins selbe WLAN, U-Heft auf beiden öffnen. Eins zeigt den QR-Code, das andere scannt ihn. '
            'Ohne Server, ohne Konto.',
            style: t.muted,
          ),
          const SizedBox(height: Gap.l),
          FilledButton.icon(
            onPressed: onShow,
            icon: const Icon(Icons.qr_code_rounded),
            label: const Text('QR-Code zeigen'),
          ),
          const SizedBox(height: Gap.s),
          OutlinedButton.icon(
            onPressed: onScan,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: const Text('QR-Code scannen'),
          ),
          if (onScanGallery != null)
            TextButton(onPressed: onScanGallery, child: const Text('QR-Code aus Fotos wählen (Debug)')),
        ],
      ),
    );
  }
}
