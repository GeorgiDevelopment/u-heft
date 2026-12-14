import 'dart:io';
import 'dart:math';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uheft/domain/calendar/ics.dart';

/// Übergibt [event] an die Kalender-App des Geräts – es verlässt das Gerät nicht.
///
/// Zuerst über den Termin-Dialog der Kalender-App. Meldet sich keine dafür (manche Kalender-Apps unter Android,
/// unter iOS ohne Kalenderzugriff), als .ics-Datei über „Teilen“, damit man sie in einer Kalender-App öffnet.
/// Liefert `false`, wenn beides nicht geklappt hat.
Future<bool> addEventToCalendar(BuildContext context, CalendarEvent event) async {
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  try {
    final added = await Add2Calendar.addEvent2Cal(
      Event(
        title: event.title,
        description: event.description,
        location: event.location ?? '',
        startDate: event.start,
        endDate: event.end,
      ),
    );
    if (added) return true;
  } on Object {
    // Weiter mit der .ics-Datei.
  }
  return await _shareIcs(event, origin);
}

Future<bool> _shareIcs(CalendarEvent event, Rect? origin) async {
  File? file;
  try {
    final now = DateTime.now();
    final uid = '${now.microsecondsSinceEpoch}-${Random().nextInt(1 << 32)}@uheft';
    final dir = await getTemporaryDirectory();
    file = File(p.join(dir.path, 'termin.ics'));
    await file.writeAsString(buildIcs(event, uid: uid, stamp: now));
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'text/calendar')],
        title: event.title,
        sharePositionOrigin: origin,
      ),
    );
    return result.status != ShareResultStatus.unavailable;
  } on Object {
    return false;
  } finally {
    if (file != null && file.existsSync()) await file.delete();
  }
}

/// Hinweis, wenn weder Kalender-App noch „Teilen“ geklappt hat.
const calendarUnavailable = 'Keine Kalender-App gefunden. Installier eine Kalender-App und versuch es noch einmal.';
