import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/app_sheet.dart';
import 'package:uheft/core/widgets/date_inputs.dart';
import 'package:uheft/core/widgets/month_calendar.dart';
import 'package:uheft/core/widgets/time_wheel.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/age_window.dart';
import 'package:uheft/domain/time/format.dart';

/// Ergebnis von [showAppointmentSheet].
@immutable
sealed class AppointmentResult {
  const new();
}

/// Gewählter Termin: Datum (UTC-Mitternacht) und Uhrzeit „HH:mm“ – die Uhrzeit fehlt nie.
final class AppointmentPicked extends AppointmentResult {
  const new(this.date, this.time);

  final DateTime date;
  final String time;

  @override
  bool operator ==(Object other) => other is AppointmentPicked && other.date == date && other.time == time;

  @override
  int get hashCode => Object.hash(date, time);

  @override
  String toString() => 'AppointmentPicked(${formatDate(date)}, $time)';
}

/// „Auslassen“ gewählt (nur mit `allowSkip`).
final class AppointmentSkipped extends AppointmentResult {
  const new();
}

/// „Termin entfernen“ gewählt (nur mit `allowRemove`): Die Untersuchung bleibt vorgesehen, nur ohne Termin.
final class AppointmentRemoved extends AppointmentResult {
  const new();
}

/// Termin wählen: Monatskalender mit markiertem [recommended] (kräftig) und [possible] (hell) Zeitraum.
/// Jeder Tag ab [first] (sonst 2000) bis zwei Jahre im Voraus ist wählbar – auch vergangene Tage, etwa für
/// einen schon stattgefundenen Termin. Darunter die Uhrzeit als Drehrad (Pflicht, Vorgabe [initialTime]
/// bzw. 09:00). Mit [allowRemove] lässt sich ein eingetragener Termin entfernen, mit [allowSkip] die Untersuchung
/// auslassen. Abbrechen liefert `null`.
Future<AppointmentResult?> showAppointmentSheet(
  BuildContext context,
  WidgetRef ref, {
  required String title,
  DateRange? recommended,
  DateRange? possible,
  DateTime? initialDate,
  String? initialTime,
  DateTime? first,
  bool allowSkip = false,
  bool allowRemove = false,
}) {
  final today = ref.read(todayProvider);
  final firstDate = dateOnly(first ?? DateTime.utc(2000));
  return showAppSheet<AppointmentResult>(
    context,
    builder: (_) => _AppointmentSheet(
      title: title,
      today: today,
      recommended: recommended,
      possible: possible,
      first: firstDate,
      allowSkip: allowSkip,
      allowRemove: allowRemove,
      initialDate: initialDate == null || initialDate.isBefore(firstDate) ? null : dateOnly(initialDate),
      initialTime: parseTime(initialTime) == null ? '09:00' : initialTime!,
    ),
  );
}

class _AppointmentSheet extends StatefulWidget {
  const new({
    required this.title,
    required this.today,
    required this.first,
    required this.allowSkip,
    required this.allowRemove,
    required this.initialTime,
    this.recommended,
    this.possible,
    this.initialDate,
  });

  final String title;
  final DateTime today;
  final DateTime first;
  final bool allowSkip;
  final bool allowRemove;
  final DateRange? recommended;
  final DateRange? possible;
  final DateTime? initialDate;
  final String initialTime;

  @override
  State<_AppointmentSheet> createState() => _AppointmentSheetState();
}

class _AppointmentSheetState extends State<_AppointmentSheet> {
  late DateTime? _date = widget.initialDate;
  late String _time = widget.initialTime;

  /// Ohne Termin: Beginn der Empfehlung, wenn sie noch kommt, sonst heute.
  DateTime _defaultDay() {
    final start = widget.recommended?.first;
    return start != null && start.isAfter(widget.today) ? start : widget.today;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final recommended = widget.recommended;
    // „Noch möglich“ nur zeigen, wenn es über die Empfehlung hinausgeht. Es markiert nur – wählbar bleibt jeder Tag
    // (z. B. für einen späteren Termin als Selbstzahler).
    final p = widget.possible;
    final possible =
        p != null && (recommended == null || p.first.isBefore(recommended.first) || p.last.isAfter(recommended.last))
        ? p
        : null;
    final date = _date;
    return AppSheetBody(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.title, style: t.textTheme.titleLarge),
          if (recommended != null) ...[
            Text('Empfohlen: ${formatRange(recommended)}', style: t.muted),
            if (possible != null && possible.last.isAfter(recommended.last))
              Text('Noch möglich bis ${formatDate(possible.last)}', style: t.muted),
          ] else if (possible != null)
            Text('Möglich: ${formatRange(possible)}', style: t.muted),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MonthCalendar(
            today: widget.today,
            first: widget.first,
            last: addDays(widget.today, maxDaysAhead),
            selected: date,
            initialMonth: _defaultDay(),
            recommended: recommended,
            possible: possible,
            onSelect: (d) => setState(() => _date = d),
          ),
          const SizedBox(height: Gap.s),
          TimeWheel(label: 'Uhrzeit', value: _time, onChanged: (v) => _time = v),
          const SizedBox(height: Gap.m),
          FilledButton(
            onPressed: date == null ? null : () => Navigator.pop(context, AppointmentPicked(_date!, _time)),
            child: Text(switch (date) {
              null => 'Tag wählen',
              // Schon vorbei: Danach lässt sich direkt das Ergebnis eintragen.
              _ when date.isBefore(widget.today) => 'War am ${formatDate(date)} – speichern',
              _ => 'Termin am ${formatDate(date)} speichern',
            }),
          ),
          // Abgesetzt vom Speichern – eine bewusste andere Entscheidung, keine Nebenaktion.
          if (widget.allowRemove || widget.allowSkip) ...[
            const SizedBox(height: Gap.l),
            const Divider(height: 1),
            const SizedBox(height: Gap.l),
            // Nebeneinander, damit das Sheet auch mit Kalender und Uhrzeit ohne Scrollen passt.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Gap.s,
                children: [
                  if (widget.allowRemove)
                    Expanded(
                      flex: 3,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: Gap.s)),
                        onPressed: () => Navigator.pop(context, const AppointmentRemoved()),
                        icon: const Icon(Icons.event_busy_rounded),
                        label: const Text('Termin entfernen'),
                      ),
                    ),
                  if (widget.allowSkip)
                    Expanded(
                      flex: 2,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: Gap.s),
                          foregroundColor: t.colorScheme.error,
                          side: BorderSide(color: t.colorScheme.error),
                        ),
                        onPressed: () => Navigator.pop(context, const AppointmentSkipped()),
                        icon: const Icon(Icons.do_not_disturb_on_outlined),
                        label: const Text('Auslassen'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
