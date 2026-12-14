import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/core/widgets/app_sheet.dart';
import 'package:uheft/core/widgets/month_calendar.dart';
import 'package:uheft/core/widgets/time_wheel.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/format.dart';

/// Datum wählen – im selben Kalender wie Termine ([MonthCalendar]), Eintippen möglich.
/// Ohne Angaben: ab 2000 bis zwei Jahre nach heute (aus `todayProvider`); mit [past] nur bis heute – für
/// Geschehenes wie „geimpft am“ oder „gemessen am“. Liefert UTC-Mitternacht.
Future<DateTime?> pickDate(
  BuildContext context,
  WidgetRef ref, {
  DateTime? initial,
  DateTime? first,
  DateTime? last,
  bool past = false,
  String? help,
}) {
  final today = ref.read(todayProvider);
  final lastDate = dateOnly(last ?? (past ? today : addDays(today, maxDaysAhead)));
  final firstDate = dateOnly(first ?? DateTime.utc(2000));
  final init = initial == null || initial.isBefore(firstDate) || initial.isAfter(lastDate) ? null : dateOnly(initial);
  return showPickerSheet<DateTime>(
    context,
    title: help ?? 'Datum wählen',
    initial: init,
    action: (d) => d == null ? 'Tag wählen' : 'Übernehmen',
    builder: (value, onChanged) => MonthCalendar(
      today: today,
      first: firstDate,
      last: lastDate,
      selected: value,
      // Ohne Datum bei heute beginnen, sofern wählbar.
      initialMonth: today.isAfter(lastDate) ? lastDate : (today.isBefore(firstDate) ? firstDate : today),
      onSelect: onChanged,
    ),
  );
}

/// Uhrzeit wählen (Drehrad wie im Termin-Sheet); Vorgabe [initial] („HH:mm“), sonst 09:00. Liefert „HH:mm“.
Future<String?> pickTime(BuildContext context, {String? initial, String? help}) => showPickerSheet<String>(
  context,
  title: help ?? 'Uhrzeit',
  initial: parseTime(initial) == null ? '09:00' : initial,
  action: (_) => 'Übernehmen',
  builder: (value, onChanged) => TimeWheel(value: value!, onChanged: onChanged),
);

/// So weit im Voraus ist jedes Datum wählbar (zwei Jahre).
const maxDaysAhead = 730;

/// Bottom-Sheet für eine Auswahl: Titel, [builder] mit aktuellem Wert, Knopf zum Übernehmen
/// (ohne Wert gesperrt). Abbrechen liefert `null`.
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required String Function(T? value) action,
  required Widget Function(T? value, ValueChanged<T> onChanged) builder,
  T? initial,
}) => showAppSheet<T>(
  context,
  builder: (_) => _PickerSheet<T>(title: title, initial: initial, action: action, builder: builder),
);

class _PickerSheet<T> extends StatefulWidget {
  const new({required this.title, required this.action, required this.builder, this.initial});

  final String title;
  final T? initial;
  final String Function(T? value) action;
  final Widget Function(T? value, ValueChanged<T> onChanged) builder;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  late T? _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final value = _value;
    return AppSheetBody(
      header: Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.builder(value, (v) => setState(() => _value = v)),
          const SizedBox(height: Gap.l),
          FilledButton(
            onPressed: value == null ? null : () => Navigator.pop(context, _value),
            child: Text(widget.action(value)),
          ),
        ],
      ),
    );
  }
}

/// Antippbares Feld mit Beschriftung, z. B. für Datum oder Uhrzeit.
class PickerField extends StatelessWidget {
  const new({required this.label, required this.value, required this.onTap, super.key, this.icon});

  /// Datumsfeld.
  factory date({required String label, required DateTime? value, required VoidCallback onTap, Key? key}) => PickerField(
    key: key,
    label: label,
    value: value == null ? null : formatDate(value),
    onTap: onTap,
    icon: Icons.event_rounded,
  );

  final String label;
  final String? value;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: AppRadius.control,
    onTap: onTap,
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, suffixIcon: icon == null ? null : Icon(icon)),
      isEmpty: value == null,
      child: Text(value ?? ''),
    ),
  );
}
