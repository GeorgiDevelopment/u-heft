import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';

/// Farbe und Symbol je Impfstatus – nie nur Farbe, immer auch Text.
/// Bewusst ohne Alarmfarbe: Nachholbares ist kein „überfällig“.
({IconData icon, Color color}) vaccinationStyle(DoseStatus s, ColorScheme scheme) => switch (s) {
  DoseStatus.done => (icon: Icons.check_circle_rounded, color: StatusStyle.of(ExamStatus.done, scheme).color),
  DoseStatus.due => (icon: Icons.vaccines_rounded, color: StatusStyle.of(ExamStatus.due, scheme).color),
  DoseStatus.upcoming => (icon: Icons.schedule_rounded, color: StatusStyle.of(ExamStatus.upcoming, scheme).color),
  DoseStatus.catchUp => (icon: Icons.history_rounded, color: StatusStyle.of(ExamStatus.planned, scheme).color),
  DoseStatus.later => (icon: Icons.more_horiz_rounded, color: scheme.outline),
  DoseStatus.closed => (icon: Icons.remove_circle_outline_rounded, color: scheme.outline),
};

class VaccinationStatusChip extends StatelessWidget {
  const new(this.status, {super.key});

  final DoseStatus status;

  @override
  Widget build(BuildContext context) {
    final style = vaccinationStyle(status, Theme.of(context).colorScheme);
    final label = VaccinationTexts.chip(status);
    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: style.color.withValues(alpha: 0.14), borderRadius: AppRadius.pill),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(style.icon, size: 16, color: style.color),
            const SizedBox(width: 4),
            Flexible(
              child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: style.color)),
            ),
          ],
        ),
      ),
    );
  }
}
