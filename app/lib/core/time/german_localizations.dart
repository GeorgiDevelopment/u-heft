import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

/// Deutsche Material-Texte mit alltagstauglicher Datumseingabe: Der Standard
/// akzeptiert im Datumsdialog nur „5.3.2026“, nicht das übliche „05.03.2026“.
/// Daten zeigt sie wie die übrige App mit Monat als Zahl („Mo., 15.02.“).
class GermanMaterialLocalizations extends MaterialLocalizationDe {
  new()
    : super(
        fullYearFormat: intl.DateFormat.y('de'),
        compactDateFormat: intl.DateFormat('dd.MM.yyyy', 'de'),
        shortDateFormat: intl.DateFormat('dd.MM.yyyy', 'de'),
        mediumDateFormat: intl.DateFormat('EEE, dd.MM.', 'de'),
        longDateFormat: intl.DateFormat('EEEE, dd.MM.yyyy', 'de'),
        yearMonthFormat: intl.DateFormat.yMMMM('de'),
        shortMonthDayFormat: intl.DateFormat('dd.MM.', 'de'),
        decimalFormat: intl.NumberFormat.decimalPattern('de'),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', 'de'),
      );

  static const LocalizationsDelegate<MaterialLocalizations> delegate = _Delegate();

  @override
  DateTime? parseCompactDate(String? inputString) => parseGermanDate(inputString);
}

/// „5.3.2026“, „05.03.2026“ oder „05.03.26“ → Datum; sonst `null`.
DateTime? parseGermanDate(String? input) {
  final m = RegExp(r'^\s*(\d{1,2})\s*\.\s*(\d{1,2})\s*\.\s*(\d{2}|\d{4})\s*$').firstMatch(input ?? '');
  if (m == null) return null;
  final day = int.parse(m[1]!);
  final month = int.parse(m[2]!);
  var year = int.parse(m[3]!);
  if (m[3]!.length == 2) year += 2000;
  final date = DateTime(year, month, day);
  // DateTime rechnet „31.02.“ in den März um – das ist keine gültige Eingabe.
  return date.day == day && date.month == month ? date : null;
}

class _Delegate extends LocalizationsDelegate<MaterialLocalizations> {
  const new();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'de';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // Lädt nebenbei die deutschen Datumsdaten für intl.
    await GlobalMaterialLocalizations.delegate.load(locale);
    return GermanMaterialLocalizations();
  }

  @override
  bool shouldReload(_Delegate old) => false;
}
