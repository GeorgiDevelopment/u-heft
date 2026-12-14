import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/widgets/common.dart';

/// Stand eines gekoppelten Handys als Icon + Text.
class PeerStatusPill extends StatelessWidget {
  const new({required this.nearby, required this.syncing, super.key});

  final bool nearby;
  final bool syncing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, icon, color) = syncing
        ? ('Gleicht ab …', Icons.sync_rounded, scheme.primary)
        : nearby
        ? ('In der Nähe', Icons.wifi_rounded, scheme.primary)
        : ('Nicht in der Nähe', Icons.wifi_off_rounded, scheme.outline);
    return StatusPill(label: label, icon: icon, color: color);
  }
}
