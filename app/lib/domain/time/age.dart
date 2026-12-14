/// Datumsrechnung ohne Uhrzeit. Alle Werte werden als UTC-Mitternacht
/// geführt, damit Sommerzeit keine Tage verschluckt.
library;

import 'package:meta/meta.dart';

DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

DateTime today() => dateOnly(DateTime.now());

DateTime addDays(DateTime d, int days) => DateTime.utc(d.year, d.month, d.day + days);

/// Addiert Monate und kappt auf das Monatsende (31.01. + 1 Monat = 28./29.02.).
DateTime addMonths(DateTime d, int months) {
  final totalMonths = d.year * 12 + (d.month - 1) + months;
  final year = totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final lastDay = DateTime.utc(year, month + 1, 0).day;
  return DateTime.utc(year, month, d.day > lastDay ? lastDay : d.day);
}

int daysBetween(DateTime from, DateTime to) => dateOnly(to).difference(dateOnly(from)).inDays;

/// Alter in Jahren, Monaten und Tagen.
@immutable
class Age {
  const new(this.years, this.months, this.days);

  /// Berechnet das Alter am Tag [at]. Vor der Geburt ist alles 0.
  factory at(DateTime birth, DateTime at) {
    final b = dateOnly(birth);
    final a = dateOnly(at);
    if (!a.isAfter(b)) return const Age(0, 0, 0);
    var totalMonths = (a.year - b.year) * 12 + (a.month - b.month);
    if (addMonths(b, totalMonths).isAfter(a)) totalMonths--;
    final days = daysBetween(addMonths(b, totalMonths), a);
    return Age(totalMonths ~/ 12, totalMonths % 12, days);
  }

  final int years;
  final int months;
  final int days;

  int get totalMonths => years * 12 + months;

  /// Menschlich lesbar: „5 Tage“, „7 Monate, 12 Tage“, „2 Jahre, 3 Monate“.
  String format() {
    String plural(int n, String one, String many) => '$n ${n == 1 ? one : many}';
    if (years == 0 && months == 0) return plural(days, 'Tag', 'Tage');
    if (years == 0) {
      return days == 0
          ? plural(months, 'Monat', 'Monate')
          : '${plural(months, 'Monat', 'Monate')}, ${plural(days, 'Tag', 'Tage')}';
    }
    return months == 0
        ? plural(years, 'Jahr', 'Jahre')
        : '${plural(years, 'Jahr', 'Jahre')}, ${plural(months, 'Monat', 'Monate')}';
  }

  @override
  bool operator ==(Object other) =>
      other is Age && other.years == years && other.months == months && other.days == days;

  @override
  int get hashCode => Object.hash(years, months, days);

  @override
  String toString() => 'Age($years y, $months m, $days d)';
}

/// Alter in (Dezimal-)Monaten für Wachstumskurven.
double ageInMonthsDecimal(DateTime birth, DateTime at) => daysBetween(birth, at) / 30.4375;

/// Korrigiertes Alter bei Frühgeborenen (Bezug: 40+0 SSW).
DateTime correctedBirthDate(DateTime birth, {required int gestationalWeeks, int gestationalDays = 0}) {
  final missingDays = 280 - (gestationalWeeks * 7 + gestationalDays);
  return missingDays > 0 ? addDays(birth, missingDays) : dateOnly(birth);
}

/// Frühgeboren laut Heft: vor 37+0 SSW.
bool isPreterm(int? gestationalWeeks) => gestationalWeeks != null && gestationalWeeks < 37;
