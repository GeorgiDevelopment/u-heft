import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/security/app_lock.dart';
import 'package:uheft/core/sync/sync_crypto.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/features/sync/application/sync_engine.dart';
import 'package:uheft/features/sync/application/sync_providers.dart';
import 'package:uheft/features/sync/presentation/family_sync_screen.dart';

/// Zeigt den QR-Code zum Koppeln und fragt nach, wenn das andere Handy ihn gescannt hat.
class FamilyInviteScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FamilyInviteScreen> createState() => _FamilyInviteScreenState();
}

class _FamilyInviteScreenState extends ConsumerState<FamilyInviteScreen> {
  PairingInvite? _invite;
  String? _problem;
  StreamSubscription<PairRequest>? _requests;
  StreamSubscription<Object>? _paired;
  late final SyncEngine _engine = ref.read(syncEngineProvider);

  @override
  void initState() {
    super.initState();
    // Der Code soll nicht in Bildschirmfotos oder im App-Umschalter landen.
    unawaited(setBlockCapture(reason: 'invite', block: true));
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_create()));
  }

  @override
  void dispose() {
    unawaited(_requests?.cancel());
    unawaited(_paired?.cancel());
    _engine.cancelInvite();
    unawaited(setBlockCapture(reason: 'invite', block: false));
    super.dispose();
  }

  Future<void> _create() async {
    final name = await askDeviceName(context, ref);
    if (!mounted) return;
    if (name == null) {
      context.pop();
      return;
    }
    _requests = _engine.pairRequests.listen(_ask);
    _paired = _engine.pairings.listen((peer) {
      if (!mounted) return;
      showSnack(context, '„${peer.name}“ ist gekoppelt – die Daten werden abgeglichen.');
      context.pop();
    });
    try {
      final invite = await _engine.invite(name);
      if (mounted) setState(() => _invite = invite);
    } on Object {
      const problem = 'Kein WLAN gefunden. Verbinde beide Handys mit demselben WLAN oder Hotspot.';
      if (mounted) setState(() => _problem = problem);
    }
  }

  Future<void> _ask(PairRequest request) async {
    final ok = await confirm(
      context,
      title: '„${request.name}“ koppeln?',
      message: 'Das Handy sieht danach alle Kinder und Einträge und kann sie ändern.',
      action: 'Koppeln',
      icon: Icons.family_restroom_rounded,
    );
    ok ? request.accept() : request.reject();
    if (!ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final invite = _invite;
    return Scaffold(
      appBar: AppBar(title: const Text('QR-Code zeigen')),
      body: ListView(
        padding: listPadding(context),
        children: [
          AppCard(
            child: Column(
              children: [
                Text('Auf dem anderen Handy: Einstellungen → Familien-Sync → QR-Code scannen.', style: t.muted),
                const SizedBox(height: Gap.l),
                if (_problem != null)
                  Text(_problem!, style: t.textTheme.bodyLarge)
                else if (invite == null)
                  const Padding(padding: EdgeInsets.all(Gap.xl), child: CircularProgressIndicator())
                else ...[
                  QrView(invite.encode()),
                  const SizedBox(height: Gap.l),
                  Text('Gilt 5 Minuten und nur einmal. Beide Handys im selben WLAN.', style: t.muted),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
