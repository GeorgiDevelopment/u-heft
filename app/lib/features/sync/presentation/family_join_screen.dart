import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/sync/transport/secure_channel.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/features/sync/application/sync_engine.dart';
import 'package:uheft/features/sync/application/sync_providers.dart';

/// Gescannter Code und Name dieses Handys.
@immutable
class JoinArgs {
  const new(this.qrText, this.deviceName);

  final String qrText;
  final String deviceName;
}

/// Nach dem Scannen: verbindet sich, wartet auf die Freigabe und gleicht zum ersten Mal ab.
class FamilyJoinScreen extends ConsumerStatefulWidget {
  const new({required this.args, super.key});

  final JoinArgs args;

  @override
  ConsumerState<FamilyJoinScreen> createState() => _FamilyJoinScreenState();
}

class _FamilyJoinScreenState extends ConsumerState<FamilyJoinScreen> {
  String? _problem;

  @override
  void initState() {
    super.initState();
    unawaited(_join());
  }

  Future<void> _join() async {
    try {
      final peer = await ref.read(syncEngineProvider).join(widget.args.qrText, widget.args.deviceName);
      if (!mounted) return;
      showSnack(context, 'Mit „${peer.name}“ gekoppelt und abgeglichen.');
      context.pop();
    } on PairingMismatchException {
      _fail('Der QR-Code passt nicht zum Handy, das geantwortet hat. Aus Sicherheitsgründen abgebrochen.');
    } on PairingRejectedException {
      _fail('Das andere Handy hat die Kopplung abgelehnt.');
    } on FormatException {
      _fail('Das ist kein U-Heft-QR-Code.');
    } on Object {
      _fail('Das andere Handy war nicht erreichbar. Sind beide im selben WLAN und ist der QR-Code noch offen?');
    }
  }

  void _fail(String problem) {
    if (mounted) setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Koppeln')),
      body: ListView(
        padding: listPadding(context),
        children: [
          AppCard(
            child: Column(
              children: [
                if (_problem == null) ...[
                  const Padding(padding: EdgeInsets.all(Gap.l), child: CircularProgressIndicator()),
                  Text('Bitte auf dem anderen Handy „Koppeln“ antippen.', style: t.textTheme.bodyLarge),
                ] else
                  Text(_problem!, style: t.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
