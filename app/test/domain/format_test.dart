import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uheft/domain/time/format.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  final date = DateTime.utc(2026, 11, 12);

  test('Termin mit und ohne Uhrzeit, kurz und lang', () {
    expect(formatAppointment(date, '09:30'), '12.11.2026, 09:30 Uhr');
    expect(formatAppointment(date, null), '12.11.2026');
    expect(formatAppointment(date, '09:30', long: true), 'Donnerstag, 12.11.2026, 09:30 Uhr');
  });

  test('Terminbeginn für den Kalender: Ortszeit, ohne gültige Uhrzeit um 9 Uhr', () {
    expect(appointmentStart(date, '14:05'), DateTime(2026, 11, 12, 14, 5));
    expect(appointmentStart(date, null), DateTime(2026, 11, 12, 9));
    expect(appointmentStart(date, 'kaputt'), DateTime(2026, 11, 12, 9));
  });
}
