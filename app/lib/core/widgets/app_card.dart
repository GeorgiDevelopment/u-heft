import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';

/// Hervorhebung einer Karte – mehr Varianten gibt es bewusst nicht.
enum CardTone {
  /// Standard: ruhige Fläche.
  normal,

  /// Das Wichtigste auf dem Bildschirm (z. B. „Steht als Nächstes an“).
  accent,

  /// Warnung mit Handlungsbedarf.
  warning,
}

/// Die einzige Karte der App: Radius und Farbe aus dem Theme, antippbar mit [onTap].
class AppCard extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.onTap,
    this.onLongPress,
    this.tone = CardTone.normal,
    this.padding = const EdgeInsets.all(Gap.l),
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final CardTone tone;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (color, onColor) = switch (tone) {
      CardTone.normal => (null, null),
      CardTone.accent => (scheme.primaryContainer, scheme.onPrimaryContainer),
      CardTone.warning => (scheme.errorContainer, scheme.onErrorContainer),
    };
    Widget content = Padding(padding: padding, child: child);
    if (onColor != null) {
      content = IconTheme.merge(
        data: IconThemeData(color: onColor),
        child: DefaultTextStyle.merge(
          style: TextStyle(color: onColor),
          child: content,
        ),
      );
    }
    return Card(
      color: color,
      clipBehavior: Clip.antiAlias,
      child: onTap == null && onLongPress == null
          ? content
          : InkWell(onTap: onTap, onLongPress: onLongPress, child: content),
    );
  }
}
