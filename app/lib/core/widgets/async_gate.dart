import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/widgets/common.dart';

/// Zeigt [child] erst, wenn die Daten gelesen sind: Dauert das Laden, erscheint eine Ladeanzeige, bei einem Fehler
/// eine Meldung. So sieht nichts aus wie „noch nichts eingetragen“, solange der Stand gar nicht bekannt ist.
class AsyncGate extends StatelessWidget {
  const new({required this.state, required this.child, super.key});

  final AsyncValue<void> state;
  final Widget child;

  static const errorTitle = 'Daten konnten nicht gelesen werden';

  /// Erst danach erscheint die Ladeanzeige – schnelles Laden soll nicht flackern.
  static const spinnerDelay = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    if (state.hasError) {
      return const EmptyState(
        icon: Icons.error_outline_rounded,
        title: errorTitle,
        message: 'Starte die App neu. Bleibt das Problem, schreib an ${Brand.supportEmail}.',
      );
    }
    return state.hasValue ? child : const _DelayedSpinner();
  }
}

class _DelayedSpinner extends StatefulWidget {
  const new();

  @override
  State<_DelayedSpinner> createState() => _DelayedSpinnerState();
}

class _DelayedSpinnerState extends State<_DelayedSpinner> {
  late final Timer _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(AsyncGate.spinnerDelay, () => setState(() => _visible = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _visible ? const Center(child: CircularProgressIndicator()) : const SizedBox.shrink();
}
