import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/time/german_localizations.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/age_window.dart';
import 'package:uheft/domain/time/format.dart';

/// Monatskalender für jede Datumsauswahl der App: Tage zwischen [first] und [last] sind wählbar,
/// [recommended] (kräftig) und [possible] (hell) markiert. Monat/Jahr antippen springt schnell,
/// der Stift erlaubt das Datum einzutippen. Alle Daten als UTC-Mitternacht.
class MonthCalendar extends StatefulWidget {
  const new({
    required this.today,
    required this.first,
    required this.last,
    required this.selected,
    required this.onSelect,
    super.key,
    this.initialMonth,
    this.recommended,
    this.possible,
  });

  final DateTime today;
  final DateTime first;
  final DateTime last;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;

  /// Angezeigter Monat ohne [selected]; sonst der Monat von heute.
  final DateTime? initialMonth;
  final DateRange? recommended;
  final DateRange? possible;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

enum _View { days, years, months, typing }

class _MonthCalendarState extends State<MonthCalendar> {
  late DateTime _month = _clampMonth(_monthOf(widget.selected ?? widget.initialMonth ?? widget.today));
  var _view = _View.days;
  late final _text = TextEditingController(text: widget.selected == null ? '' : formatDate(widget.selected!));
  String? _error;

  static DateTime _monthOf(DateTime d) => DateTime.utc(d.year, d.month);

  DateTime _clampMonth(DateTime m) {
    if (m.isBefore(_monthOf(widget.first))) return _monthOf(widget.first);
    if (m.isAfter(_monthOf(widget.last))) return _monthOf(widget.last);
    return m;
  }

  @override
  void didUpdateWidget(MonthCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final s = widget.selected;
    if (s != null && s != oldWidget.selected && _monthOf(s) != _month) _month = _clampMonth(_monthOf(s));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool _canGo(int delta) {
    final m = DateTime.utc(_month.year, _month.month + delta);
    return !m.isBefore(_monthOf(widget.first)) && !m.isAfter(_monthOf(widget.last));
  }

  void _go(int delta) => setState(() => _month = DateTime.utc(_month.year, _month.month + delta));

  void _typed(String value) {
    final parsed = parseGermanDate(value);
    final d = parsed == null ? null : dateOnly(parsed);
    setState(() {
      if (d == null) {
        _error = value.trim().isEmpty ? null : 'Bitte als TT.MM.JJJJ eingeben';
      } else if (d.isBefore(widget.first) || d.isAfter(widget.last)) {
        _error = 'Bitte zwischen ${formatDate(widget.first)} und ${formatDate(widget.last)} wählen';
      } else {
        _error = null;
        _month = _monthOf(d);
        widget.onSelect(d);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final typing = _view == _View.typing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (_view == _View.days)
              IconButton(
                tooltip: 'Vorheriger Monat',
                onPressed: _canGo(-1) ? () => _go(-1) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              )
            else
              const SizedBox(width: 48),
            Expanded(
              child: typing
                  ? Text('Datum eintippen', textAlign: TextAlign.center, style: t.textTheme.titleMedium)
                  : TextButton.icon(
                      onPressed: () => setState(() => _view = _view == _View.days ? _View.years : _View.days),
                      iconAlignment: IconAlignment.end,
                      icon: Icon(_view == _View.days ? Icons.arrow_drop_down_rounded : Icons.arrow_drop_up_rounded),
                      label: Text(
                        DateFormat('MMMM yyyy', 'de').format(_month),
                        style: t.textTheme.titleMedium?.copyWith(color: t.colorScheme.onSurface),
                      ),
                    ),
            ),
            if (_view == _View.days)
              IconButton(
                tooltip: 'Nächster Monat',
                onPressed: _canGo(1) ? () => _go(1) : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            IconButton(
              tooltip: typing ? 'Kalender' : 'Datum eintippen',
              onPressed: () => setState(() => _view = typing ? _View.days : _View.typing),
              icon: Icon(typing ? Icons.calendar_month_rounded : Icons.edit_outlined),
            ),
          ],
        ),
        switch (_view) {
          _View.days => _MonthGrid(
            month: _month,
            today: widget.today,
            first: widget.first,
            last: widget.last,
            selected: widget.selected,
            recommended: widget.recommended,
            possible: widget.possible,
            onSelect: widget.onSelect,
          ),
          _View.years => _ChoiceGrid(
            labels: [for (var y = widget.first.year; y <= widget.last.year; y++) '$y'],
            selected: _month.year - widget.first.year,
            onSelect: (i) => setState(() {
              _month = _clampMonth(DateTime.utc(widget.first.year + i, _month.month));
              _view = _View.months;
            }),
          ),
          _View.months => _ChoiceGrid(
            labels: [for (var m = 1; m <= 12; m++) DateFormat('MMM', 'de').format(DateTime.utc(2000, m))],
            selected: _month.month - 1,
            enabled: (i) => _clampMonth(DateTime.utc(_month.year, i + 1)) == DateTime.utc(_month.year, i + 1),
            onSelect: (i) => setState(() {
              _month = DateTime.utc(_month.year, i + 1);
              _view = _View.days;
            }),
          ),
          _View.typing => Padding(
            padding: const EdgeInsets.symmetric(vertical: Gap.s),
            child: TextField(
              controller: _text,
              autofocus: true,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(labelText: 'Datum', hintText: 'TT.MM.JJJJ', errorText: _error),
              onChanged: _typed,
            ),
          ),
        },
        if (_view == _View.days && (widget.recommended != null || widget.possible != null)) ...[
          const SizedBox(height: Gap.s),
          Wrap(
            spacing: Gap.l,
            runSpacing: Gap.xs,
            children: [
              if (widget.recommended != null) _Legend(color: t.colorScheme.primaryContainer, label: 'empfohlen'),
              if (widget.possible != null) _Legend(color: _possibleColor(t.colorScheme), label: 'noch möglich'),
            ],
          ),
        ],
      ],
    );
  }
}

Color _possibleColor(ColorScheme scheme) => scheme.primaryContainer.withValues(alpha: 0.35);

class _MonthGrid extends StatelessWidget {
  const new({
    required this.month,
    required this.today,
    required this.first,
    required this.last,
    required this.selected,
    required this.onSelect,
    this.recommended,
    this.possible,
  });

  final DateTime month;
  final DateTime today;
  final DateTime first;
  final DateTime last;
  final DateTime? selected;
  final DateRange? recommended;
  final DateRange? possible;
  final ValueChanged<DateTime> onSelect;

  static const _weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final scheme = t.colorScheme;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final offset = month.weekday - 1;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.xs),
          child: Row(
            children: [
              for (final w in _weekdays)
                Expanded(
                  child: Text(
                    w,
                    textAlign: TextAlign.center,
                    style: t.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
            ],
          ),
        ),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          // Flacher als hoch: Mit Uhrzeit und Knöpfen bleibt das Sheet so deutlich unter Bildschirmhöhe.
          childAspectRatio: 1.3,
          children: [
            for (var i = 0; i < offset; i++) const SizedBox.shrink(),
            for (var day = 1; day <= days; day++) _day(context, DateTime.utc(month.year, month.month, day)),
          ],
        ),
      ],
    );
  }

  Widget _day(BuildContext context, DateTime d) {
    final t = Theme.of(context);
    final scheme = t.colorScheme;
    final enabled = !d.isBefore(first) && !d.isAfter(last);
    final isSelected = d == selected;
    final inRecommended = enabled && (recommended?.contains(d) ?? false);
    final inPossible = enabled && (possible?.contains(d) ?? false);
    final background = isSelected
        ? scheme.primary
        : inRecommended
        ? scheme.primaryContainer
        : inPossible
        ? _possibleColor(scheme)
        : null;
    final foreground = isSelected
        ? scheme.onPrimary
        : !enabled
        ? scheme.onSurface.withValues(alpha: 0.38)
        : inRecommended
        ? scheme.onPrimaryContainer
        : scheme.onSurface;
    final label = [
      formatDateLong(d),
      if (inRecommended) 'empfohlen' else if (inPossible) 'noch möglich',
      if (d == today) 'heute',
    ].join(', ');
    return Semantics(
      button: enabled,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: background ?? Colors.transparent,
          shape: CircleBorder(side: d == today && !isSelected ? BorderSide(color: scheme.primary) : BorderSide.none),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: enabled ? () => onSelect(d) : null,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('${d.day}', style: t.textTheme.bodyLarge?.copyWith(color: foreground)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Jahre bzw. Monate zum schnellen Springen; die gewählte Zeile ist zu sehen.
class _ChoiceGrid extends StatefulWidget {
  const new({required this.labels, required this.selected, required this.onSelect, this.enabled});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;
  final bool Function(int index)? enabled;

  @override
  State<_ChoiceGrid> createState() => _ChoiceGridState();
}

class _ChoiceGridState extends State<_ChoiceGrid> {
  static const _rowHeight = 44.0;
  static const _maxHeight = 280.0;

  late final ScrollController _scroll = ScrollController(initialScrollOffset: _initialOffset());

  double _initialOffset() {
    final rows = (widget.labels.length / 4).ceil();
    final max = rows * (_rowHeight + Gap.xs) - Gap.xs - _maxHeight;
    final row = widget.selected ~/ 4;
    return (row * (_rowHeight + Gap.xs) - _maxHeight / 2).clamp(0, max < 0 ? 0 : max);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: _maxHeight),
    child: GridView.builder(
      controller: _scroll,
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisExtent: _rowHeight,
        mainAxisSpacing: Gap.xs,
        crossAxisSpacing: Gap.xs,
      ),
      itemCount: widget.labels.length,
      itemBuilder: (_, i) {
        final label = Text(widget.labels[i]);
        if (i == widget.selected) return FilledButton(onPressed: () => widget.onSelect(i), child: label);
        final on = widget.enabled?.call(i) ?? true;
        return TextButton(onPressed: on ? () => widget.onSelect(i) : null, child: label);
      },
    ),
  );
}

class _Legend extends StatelessWidget {
  const new({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: Gap.xs),
      Text(label, style: Theme.of(context).muted),
    ],
  );
}
