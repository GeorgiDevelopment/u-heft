import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';
import 'package:uheft/domain/vaccination/vaccination_texts.dart';
import 'package:uheft/features/vaccination/presentation/vaccination_style.dart';

/// Zeile mit Zeitstrahl links (Linie + Markierung) und Inhalt rechts.
class RailRow extends StatelessWidget {
  const new({
    required this.isFirst,
    required this.isLast,
    required this.showTodayMarker,
    required this.child,
    super.key,
  });

  final bool isFirst;
  final bool isLast;
  final bool showTodayMarker;

  /// `TimelineTile` oder `VaccinationTile` – liefern Markierung und Karte.
  final RailContent child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTodayMarker)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: Divider(color: t.colorScheme.primary, thickness: 2)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('Heute', style: t.textTheme.labelLarge?.copyWith(color: t.colorScheme.primary)),
                ),
                Expanded(child: Divider(color: t.colorScheme.primary, thickness: 2)),
              ],
            ),
          ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 56,
                child: Column(
                  children: [
                    Expanded(
                      child: Container(width: 2, color: isFirst ? Colors.transparent : t.colorScheme.outlineVariant),
                    ),
                    child.marker(context),
                    Expanded(
                      child: Container(width: 2, color: isLast ? Colors.transparent : t.colorScheme.outlineVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: child),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Inhalt einer Zeile: Karte plus Markierung auf dem Zeitstrahl.
abstract class RailContent extends StatelessWidget {
  const new({super.key});

  Widget marker(BuildContext context);
}

/// Karte mit Titel/Untertitel links und Status rechts (bei großer Schrift darunter).
class _TileCard extends StatelessWidget {
  const new({required this.lines, required this.trailing, this.color, this.onTap, this.dense = false});

  final List<Widget> lines;
  final Widget trailing;
  final Color? color;
  final VoidCallback? onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final stacked = MediaQuery.textScalerOf(context).scale(10) > 13;
    return Card(
      color: color,
      child: InkWell(
        borderRadius: AppRadius.card,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: dense ? 10 : 14),
          child: Flex(
            direction: stacked ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: stacked ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Flexible(
                fit: stacked ? FlexFit.loose : FlexFit.tight,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: lines),
              ),
              const SizedBox(width: 8, height: 6),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class VaccinationTile extends RailContent {
  const new({required this.group, required this.birth, required this.onTap, super.key});

  final VaccinationGroup group;
  final DateTime birth;
  final VoidCallback? onTap;

  @override
  Widget marker(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = group.kind == VaccinationGroupKind.planned
        ? StatusStyle.of(ExamStatus.planned, scheme).color
        : vaccinationStyle(group.status, scheme).color;
    final filled = group.kind == VaccinationGroupKind.done;
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : scheme.surface,
        border: Border.all(color: color, width: 2.5),
      ),
      child: Icon(Icons.vaccines_rounded, size: 16, color: filled ? scheme.surface : color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final visit = group.visit;
    final detail = switch (group.kind) {
      VaccinationGroupKind.planned => VaccinationTexts.appointment(visit!.date, visit.time),
      VaccinationGroupKind.open => VaccinationTexts.status(
        group.doses.firstWhere((d) => d.dose.status == group.status).dose,
      ),
      VaccinationGroupKind.done => null,
    };
    final muted = t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant);
    return _TileCard(
      dense: true,
      onTap: onTap,
      lines: [
        Text(VaccinationTexts.groupTitle(group, birth), style: t.textTheme.titleSmall),
        Text(VaccinationTexts.doseList(group.doses), style: muted),
        if (detail != null) Text(detail, style: muted),
      ],
      trailing: switch (group.kind) {
        // Termin steht schon im Text – nur das Symbol, damit der Text Platz hat.
        VaccinationGroupKind.planned => const StatusChip(ExamStatus.planned, compact: true),
        VaccinationGroupKind.done => const StatusChip(ExamStatus.done, compact: true),
        VaccinationGroupKind.open when group.status == DoseStatus.later => const SizedBox.shrink(),
        VaccinationGroupKind.open => VaccinationStatusChip(group.status),
      },
    );
  }
}

class TimelineTile extends RailContent {
  const new({required this.entry, required this.exam, super.key});

  final ScheduleEntry entry;
  final Examination? exam;

  String _subtitle() {
    final e = exam;
    switch (entry.status) {
      case ExamStatus.done:
        final result = switch (e?.noFindings) {
          true => ' · keine Auffälligkeiten',
          false => ' · Auffälligkeiten zur Beobachtung',
          null => '',
        };
        return 'durchgeführt am ${formatDate(entry.progress.performedDate!)}$result';
      case ExamStatus.planned:
        return 'Termin am ${formatAppointment(entry.progress.plannedDate!, e?.plannedTime)}';
      case ExamStatus.declined:
        return 'Ausgelassen – antippen zum Zurückholen';
      case ExamStatus.overdue:
        return 'noch bis ${formatDate(entry.tolerance.last)} möglich';
      case ExamStatus.due:
      case ExamStatus.missed:
      case ExamStatus.upcoming:
      case ExamStatus.later:
        return formatRange(entry.window);
    }
  }

  @override
  Widget marker(BuildContext context) {
    final t = Theme.of(context);
    final style = StatusStyle.of(entry.status, t.colorScheme);
    if (!entry.definition.isScreening) return ExamBadge(entry.definition.title, entry.status);
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: entry.status == ExamStatus.done ? style.color : t.colorScheme.surface,
        border: Border.all(color: style.color, width: 2.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final def = entry.definition;
    final style = StatusStyle.of(entry.status, t.colorScheme);
    final small = def.isScreening;
    // Ausgelassenes grau – bleibt sichtbar, damit man es zurückholen kann.
    final skipped = entry.status == ExamStatus.declined;
    final titleColor = skipped ? t.colorScheme.onSurfaceVariant : null;
    return _TileCard(
      dense: small,
      color: entry.status.needsAttention ? style.color.withValues(alpha: 0.08) : null,
      onTap: () => context.push(Routes.exam(def.id)),
      lines: [
        Text(def.title, style: (small ? t.textTheme.titleSmall : t.textTheme.titleMedium)?.copyWith(color: titleColor)),
        if (!small) Text(def.periodLabel, style: t.textTheme.bodyMedium?.copyWith(color: titleColor)),
        const SizedBox(height: 2),
        Text(_subtitle(), style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurfaceVariant)),
      ],
      trailing: StatusChip(entry.status, compact: !(entry.status.needsAttention || entry.status == ExamStatus.planned)),
    );
  }
}
