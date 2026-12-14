import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/domain/time/format.dart';

/// Uhrzeit als Drehrad (24 h) – auf iOS und Android gleich. [value] und [onChanged] als „HH:mm“. [label] steht links
/// neben dem Rad, damit es in hohen Sheets keine eigene Zeile braucht.
class TimeWheel extends StatefulWidget {
  const new({required this.value, required this.onChanged, super.key, this.label});

  final String value;
  final ValueChanged<String> onChanged;
  final String? label;

  @override
  State<TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<TimeWheel> {
  static const _itemExtent = 36.0;

  late final (int, int) _initial = parseTime(widget.value) ?? (9, 0);
  late int _hour = _initial.$1;
  late int _minute = _initial.$2;
  late final _hours = FixedExtentScrollController(initialItem: _hour);
  late final _minutes = FixedExtentScrollController(initialItem: _minute);

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _changed() => widget.onChanged(formatTime(_hour, _minute));

  Widget _wheel(String label, FixedExtentScrollController controller, int count, ValueChanged<int> onChanged) {
    final style = Theme.of(context).textTheme.headlineSmall;
    return SizedBox(
      width: 72,
      child: Semantics(
        label: label,
        child: CupertinoPicker(
          scrollController: controller,
          itemExtent: _itemExtent,
          looping: true,
          selectionOverlay: const SizedBox.shrink(),
          onSelectedItemChanged: onChanged,
          children: [for (var i = 0; i < count; i++) Center(child: Text(i.toString().padLeft(2, '0'), style: style))],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      height: _itemExtent * 3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Markierung der gewählten Zeile – im App-Stil statt iOS-Grau.
          Container(
            height: _itemExtent,
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              borderRadius: AppRadius.control,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.label case final label?)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: Gap.m),
                    child: Text(label, style: t.textTheme.titleSmall),
                  ),
                ),
              _wheel('Stunde', _hours, 24, (i) {
                _hour = i;
                _changed();
              }),
              Text(':', style: t.textTheme.headlineSmall),
              _wheel('Minute', _minutes, 60, (i) {
                _minute = i;
                _changed();
              }),
              const SizedBox(width: Gap.s),
              Text('Uhr', style: t.textTheme.titleMedium),
              if (widget.label != null) const SizedBox(width: Gap.m),
            ],
          ),
        ],
      ),
    );
  }
}
