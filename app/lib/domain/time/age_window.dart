import 'package:uheft/domain/time/age.dart';

/// Abstand ab Geburt, z. B. „4 Monate und 15 Tage“.
class AgeOffset {
  const new({this.months = 0, this.days = 0});
  const new days(this.days) : months = 0;
  const new weeks(int weeks) : days = weeks * 7, months = 0;
  const new months(this.months) : days = 0;
  const new years(int years) : months = years * 12, days = 0;

  final int months;
  final int days;

  DateTime from(DateTime birth) => addDays(addMonths(dateOnly(birth), months), days);
}

/// Zeitfenster `[start, end)` relativ zur Geburt; `end` ist exklusiv.
class AgeWindow {
  const new(this.start, this.end);

  final AgeOffset start;
  final AgeOffset end;

  DateRange resolve(DateTime birth) => DateRange(start.from(birth), addDays(end.from(birth), -1));
}

/// Geschlossener Datumsbereich (beide Tage inklusive).
class DateRange {
  const new(this.first, this.last);

  final DateTime first;
  final DateTime last;

  bool contains(DateTime d) {
    final x = dateOnly(d);
    return !x.isBefore(first) && !x.isAfter(last);
  }
}
