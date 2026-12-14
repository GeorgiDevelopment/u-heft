import 'dart:convert';

/// Ein Termin für die Kalender-App des Geräts.
class CalendarEvent {
  const new({
    required this.title,
    required this.description,
    required this.start,
    required this.duration,
    this.location,
  });

  final String title;
  final String description;

  /// Beginn in Ortszeit.
  final DateTime start;
  final Duration duration;
  final String? location;

  DateTime get end => start.add(duration);
}

/// [event] als iCalendar-Datei (RFC 5545). Beginn und Ende ohne Zeitzone („floating“): Die Kalender-App
/// übernimmt sie in der Ortszeit des Geräts, so wie sie in der App stehen.
String buildIcs(CalendarEvent event, {required String uid, required DateTime stamp}) {
  final location = event.location?.trim() ?? '';
  final lines = [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//U-Heft//DE',
    'CALSCALE:GREGORIAN',
    'METHOD:PUBLISH',
    'BEGIN:VEVENT',
    'UID:$uid',
    'DTSTAMP:${_dateTime(stamp.toUtc())}Z',
    'DTSTART:${_dateTime(event.start)}',
    'DTEND:${_dateTime(event.end)}',
    'SUMMARY:${_text(event.title)}',
    'DESCRIPTION:${_text(event.description)}',
    if (location.isNotEmpty) 'LOCATION:${_text(location)}',
    'END:VEVENT',
    'END:VCALENDAR',
  ];
  return lines.map(_fold).map((l) => '$l\r\n').join();
}

String _dateTime(DateTime d) =>
    '${_pad(d.year, 4)}${_pad(d.month)}${_pad(d.day)}T${_pad(d.hour)}${_pad(d.minute)}${_pad(d.second)}';

String _pad(int v, [int width = 2]) => v.toString().padLeft(width, '0');

String _text(String s) =>
    s.replaceAll(r'\', r'\\').replaceAll(';', r'\;').replaceAll(',', r'\,').replaceAll(RegExp(r'\r?\n'), r'\n');

/// Zeilen höchstens 75 Byte lang; Fortsetzungen beginnen mit einem Leerzeichen.
String _fold(String line) {
  final out = StringBuffer();
  var bytes = 0;
  for (final rune in line.runes) {
    final char = String.fromCharCode(rune);
    final size = utf8.encode(char).length;
    if (bytes + size > 75) {
      out.write('\r\n ');
      bytes = 1;
    }
    out.write(char);
    bytes += size;
  }
  return out.toString();
}
