import 'package:intl/intl.dart';
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/age.dart';

final _date = DateFormat('dd.MM.yyyy', 'de');
// Monate immer als Zahl – nie „Aug.“ neben „08“.
final _dateShort = DateFormat('dd.MM.', 'de');
final _dateLong = DateFormat('EEEE, dd.MM.yyyy', 'de');

String formatDate(DateTime d) => _date.format(d);

String formatDateLong(DateTime d) => _dateLong.format(d);

/// „05.10.2026, 09:30“ (Ortszeit).
String formatDateTime(DateTime d) {
  final local = d.toLocal();
  return '${formatDate(local)}, ${formatTime(local.hour, local.minute)}';
}

/// Uhrzeit wie gespeichert: „09:30“.
String formatTime(int hour, int minute) => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// „09:30“ → (9, 30); ungültig → `null`.
(int, int)? parseTime(String? text) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(text ?? '');
  if (m == null) return null;
  final h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!);
  return h < 24 && min < 60 ? (h, min) : null;
}

/// „12.11.2026, 09:30 Uhr“, ohne Uhrzeit nur das Datum; [long]: mit Wochentag.
String formatAppointment(DateTime date, String? time, {bool long = false}) {
  final day = long ? formatDateLong(date) : formatDate(date);
  return time == null ? day : '$day, $time Uhr';
}

/// Beginn eines Termins in Ortszeit, z. B. für den Kalender; ohne gültige Uhrzeit um 9 Uhr.
DateTime appointmentStart(DateTime date, String? time) {
  final (hour, minute) = parseTime(time) ?? (9, 0);
  return DateTime(date.year, date.month, date.day, hour, minute);
}

String formatRange(DateRange r) {
  if (r.first == r.last) return _date.format(r.first);
  final sameYear = r.first.year == r.last.year;
  return sameYear
      ? '${_dateShort.format(r.first)} – ${_date.format(r.last)}'
      : '${_date.format(r.first)} – ${_date.format(r.last)}';
}

/// „in 3 Tagen“, „morgen“, „heute“, „vor 2 Tagen“.
String relativeDays(int days) {
  if (days == 0) return 'heute';
  if (days == 1) return 'morgen';
  if (days == -1) return 'gestern';
  if (days > 0) return days < 60 ? 'in $days Tagen' : 'in ${(days / 30.4).round()} Monaten';
  final n = -days;
  return n < 60 ? 'vor $n Tagen' : 'vor ${(n / 30.4).round()} Monaten';
}

String formatWeightG(int g) =>
    g >= 10000 ? '${NumberFormat('0.0', 'de').format(g / 1000)} kg' : '${NumberFormat('#,##0', 'de').format(g)} g';

String formatCm(int mm) => '${NumberFormat('0.#', 'de').format(mm / 10)} cm';

double? bmiOf(int? weightG, int? lengthMm) {
  if (weightG == null || lengthMm == null || lengthMm == 0) return null;
  final m = lengthMm / 1000;
  return (weightG / 1000) / (m * m);
}

String formatBmi(double bmi) => '${NumberFormat('0.0', 'de').format(bmi)} kg/m²';

/// Parst deutsche Zahleneingaben („3,45“, „3.450“, „52“).
double? parseGermanNumber(String input) {
  var s = input.trim().replaceAll(' ', '');
  if (s.isEmpty) return null;
  if (s.contains(',')) {
    s = s.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^\d{1,3}(\.\d{3})+$').hasMatch(s)) {
    s = s.replaceAll('.', '');
  }
  return double.tryParse(s);
}

String ageLabel(DateTime birth, DateTime at) => Age.at(birth, at).format();
