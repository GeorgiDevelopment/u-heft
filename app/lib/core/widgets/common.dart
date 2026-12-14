/// Gemeinsame Bausteine der Oberfläche. Bildschirme nutzen diese statt eigener Stile.
library;

import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';

export 'app_card.dart';
export 'app_sheet.dart';
export 'appointment_sheet.dart';
export 'async_gate.dart';
export 'date_inputs.dart';
export 'dialogs.dart';
export 'info.dart';
export 'layout.dart';
export 'qr_view.dart';
export 'swipe_cards.dart';

/// Status als Pille: Symbol + Text in der Statusfarbe (nie nur Farbe).
class StatusPill extends StatelessWidget {
  const new({required this.label, required this.icon, required this.color, super.key, this.compact = false});

  final String label;
  final IconData icon;
  final Color color;

  /// Nur das Symbol (Text bleibt für Screenreader).
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Status: $label',
    child: Container(
      padding: EdgeInsets.symmetric(horizontal: compact ? Gap.s : 10, vertical: Gap.xs),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: AppRadius.pill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          if (!compact) ...[
            const SizedBox(width: Gap.xs),
            // Darf bei großer Schrift umbrechen statt überzulaufen.
            Flexible(
              child: ExcludeSemantics(
                child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color)),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class StatusChip extends StatelessWidget {
  const new(this.status, {super.key, this.compact = false});

  final ExamStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = StatusStyle.of(status, Theme.of(context).colorScheme);
    return StatusPill(label: style.label, icon: style.icon, color: style.color, compact: compact);
  }
}

/// Runder Badge mit dem Kurznamen der Untersuchung, gefärbt nach Status.
class ExamBadge extends StatelessWidget {
  const new(this.title, this.status, {super.key, this.size = 48});

  final String title;
  final ExamStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = StatusStyle.of(status, scheme);
    final filled = status == ExamStatus.done;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? style.color : scheme.surface,
        border: Border.all(color: style.color, width: 2.5),
      ),
      child: FittedBox(
        child: Padding(
          padding: const EdgeInsets.all(6),
          // Lange Namen (Screenings) nicht abschneiden, sondern als Symbol zeigen.
          child: title.length > 4
              ? Icon(Icons.health_and_safety_outlined, color: filled ? scheme.surface : style.color)
              : Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800, color: filled ? scheme.surface : style.color),
                ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const new(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(text, style: Theme.of(context).textTheme.titleMedium)),
        ),
        ?trailing,
      ],
    ),
  );
}

class EmptyState extends StatelessWidget {
  const new({required this.icon, required this.title, required this.message, super.key, this.action});

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    // Scrollbar, damit bei großer Schrift nichts abgeschnitten wird.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: t.colorScheme.primary),
            const SizedBox(height: 16),
            Text(title, style: t.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              message,
              style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Kleiner Wert-Block: Beschriftung oben, großer Wert darunter.
class ValueTile extends StatelessWidget {
  const new({required this.label, required this.value, super.key, this.caption});

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: t.textTheme.labelMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value, style: t.textTheme.titleLarge),
        if (caption != null) Text(caption!, style: t.muted),
      ],
    );
  }
}

/// Kurze Meldung. Mit [action] (z. B. „Rückgängig“) bleibt sie etwas länger,
/// verschwindet aber trotzdem von selbst – Flutter würde sie sonst stehen lassen.
void showSnack(BuildContext context, String message, {SnackBarAction? action}) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      action: action,
      persist: false,
      duration: Duration(seconds: action == null ? 4 : 6),
    ),
  );

/// Das gelbe Heft als Logo.
class AppLogo extends StatelessWidget {
  const new({super.key, this.height = 92});

  final double height;

  @override
  Widget build(BuildContext context) {
    final w = height * 0.78;
    return Container(
      width: w,
      height: height,
      decoration: BoxDecoration(
        color: Brand.heftYellow,
        borderRadius: BorderRadius.horizontal(left: Radius.circular(height / 20), right: Radius.circular(height / 8)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          Positioned(
            left: w / 10,
            top: 0,
            bottom: 0,
            child: Container(width: 3, color: Colors.black12),
          ),
          Center(
            child: Text(
              'U',
              style: Theme.of(context).textTheme.displayMedium
                  ?.copyWith(fontSize: height * 0.45, fontWeight: FontWeight.w900, color: Brand.accent),
            ),
          ),
        ],
      ),
    );
  }
}
