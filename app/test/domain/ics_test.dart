import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/calendar/ics.dart';

void main() {
  final stamp = DateTime.utc(2026, 10, 4, 8, 30);

  String ics({String title = 'U4 – Mia', String description = 'Gelbes Heft mitnehmen.', String? location}) => buildIcs(
    CalendarEvent(
      title: title,
      description: description,
      start: DateTime(2026, 11, 3, 9, 15),
      duration: const Duration(hours: 1),
      location: location,
    ),
    uid: 'abc@uheft',
    stamp: stamp,
  );

  test('enthält Termin in Ortszeit ohne Zeitzone', () {
    final s = ics();
    expect(s, startsWith('BEGIN:VCALENDAR\r\n'));
    expect(s, contains('DTSTART:20261103T091500\r\n'));
    expect(s, contains('DTEND:20261103T101500\r\n'));
    expect(s, contains('DTSTAMP:20261004T083000Z\r\n'));
    expect(s, contains('UID:abc@uheft\r\n'));
    expect(s, contains('SUMMARY:U4 – Mia\r\n'));
    expect(s, isNot(contains('LOCATION')));
    expect(s, endsWith('END:VCALENDAR\r\n'));
  });

  test('maskiert Sonderzeichen', () {
    final s = ics(description: 'a,b;c\\d\ne', location: 'Praxis Dr. X, Hauptstr. 1');
    expect(s, contains(r'DESCRIPTION:a\,b\;c\\d\ne'));
    expect(s, contains(r'LOCATION:Praxis Dr. X\, Hauptstr. 1'));
  });

  test('bricht lange Zeilen nach höchstens 75 Byte um', () {
    final s = ics(description: 'Früherkennung ' * 20);
    final lines = s.split('\r\n');
    expect(lines.every((l) => utf8.encode(l).length <= 75), isTrue);
    final unfolded = s.replaceAll('\r\n ', '');
    expect(unfolded, contains('DESCRIPTION:${'Früherkennung ' * 20}'.trimRight()));
  });
}
