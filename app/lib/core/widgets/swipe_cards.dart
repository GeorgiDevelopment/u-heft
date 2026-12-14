import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';

/// Karten zum Durchwischen (z. B. „Steht als Nächstes an“ → nächster Termin). Alle Karten sind gleich hoch –
/// die höchste bestimmt die Höhe, damit beim Wischen nichts springt; darunter Punkte für die Position. Screenreader blättern per Wischgeste nach oben/unten.
class SwipeCards extends StatefulWidget {
  const new({
    required this.count,
    required this.itemBuilder,
    required this.controller,
    super.key,
    this.itemLabel = 'Karte',
  });

  final int count;
  final IndexedWidgetBuilder itemBuilder;
  final PageController controller;

  /// Für Screenreader: „{itemLabel} 2 von 5“.
  final String itemLabel;

  @override
  State<SwipeCards> createState() => _SwipeCardsState();
}

class _SwipeCardsState extends State<SwipeCards> {
  final _heights = <int, double>{};

  PageController get _controller => widget.controller;

  double get _page {
    if (!_controller.hasClients || !_controller.position.haveDimensions) return _controller.initialPage.toDouble();
    return _controller.page ?? _controller.initialPage.toDouble();
  }

  /// Höhe der höchsten Karte.
  double get _height => _heights.values.fold(0, math.max);

  void _measured(int index, double height) {
    if (_heights[index] == height || !mounted) return;
    setState(() => _heights[index] = height);
  }

  @override
  void didUpdateWidget(SwipeCards oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Weggefallene Karten zählen nicht mehr mit.
    _heights.removeWhere((i, _) => i >= widget.count);
  }

  void _go(int delta) {
    final target = (_page.round() + delta).clamp(0, widget.count - 1);
    _controller.animateToPage(target, duration: const Duration(milliseconds: 300), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.count;
    final height = _height;
    // Hängt nicht von der Wischposition ab – wird beim Wischen nicht neu gebaut.
    final cards = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Alle Karten unsichtbar vermessen – auch die, die der PageView noch nicht gebaut hat.
        Offstage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < count; i++)
                _SizeReporter(onHeight: (h) => _measured(i, h), child: widget.itemBuilder(context, i)),
            ],
          ),
        ),
        SizedBox(
          height: height,
          child: PageView.builder(
            controller: _controller,
            itemCount: count,
            allowImplicitScrolling: true,
            // Kürzere Karten auf volle Höhe strecken. Wächst eine Karte, darf sie bis zur neuen Messung
            // (ein Frame) überstehen statt überzulaufen.
            itemBuilder: (context, i) => OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: height,
              maxHeight: double.infinity,
              child: widget.itemBuilder(context, i),
            ),
          ),
        ),
      ],
    );
    return AnimatedBuilder(
      animation: _controller,
      child: cards,
      builder: (context, cards) {
        final current = _page.round().clamp(0, math.max(0, count - 1)).toInt();
        String label(int i) => '${widget.itemLabel} ${i + 1} von $count';
        return Semantics(
          container: true,
          value: label(current),
          increasedValue: current < count - 1 ? label(current + 1) : null,
          decreasedValue: current > 0 ? label(current - 1) : null,
          onIncrease: current < count - 1 ? () => _go(1) : null,
          onDecrease: current > 0 ? () => _go(-1) : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ?cards,
              if (count > 1) ...[
                const SizedBox(height: Gap.s),
                ExcludeSemantics(
                  child: _Dots(count: count, current: current),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == current ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == current ? scheme.primary : scheme.outlineVariant,
              borderRadius: AppRadius.pill,
            ),
          ),
      ],
    );
  }
}

/// Meldet die Höhe des Kindes nach dem Layout.
class _SizeReporter extends SingleChildRenderObjectWidget {
  const new({required this.onHeight, super.child});

  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSizeReporter(onHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderSizeReporter renderObject) => renderObject.onHeight = onHeight;
}

class _RenderSizeReporter extends RenderProxyBox {
  new(this.onHeight);

  ValueChanged<double> onHeight;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h == _last) return;
    _last = h;
    WidgetsBinding.instance.addPostFrameCallback((_) => onHeight(h));
  }
}
