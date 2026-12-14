// Texte der Erinnerungen an einer Stelle – für die fachliche Prüfung.
// Grundsatz wie im Impfkalender: neutral („empfohlen“, „Zeitraum“), nie
// „überfällig“ oder „verpasst“, keine Aufforderungen.
import 'package:uheft/domain/reminders/notification_planner.dart';

abstract final class NotificationTexts {
  static const channelName = 'Erinnerungen';
  static const channelDescription = 'Untersuchungen, Termine und Impfungen';

  /// Ohne Namen und Untersuchung – wenn die App-Sperre an ist.
  static const genericTitle = 'U-Heft';
  static const genericBody = 'Neue Erinnerung im U-Heft';

  /// Test aus den Einstellungen (feste ID außerhalb der geplanten, die positiv sind).
  static const testId = 0;
  static const testTitle = 'U-Heft';
  static const testBody = 'So sehen Erinnerungen aus.';

  static ({String title, String body}) of(PlannedNotification n, {required bool generic}) {
    if (generic) return (title: genericTitle, body: genericBody);
    final title = switch (n.kind) {
      NotificationKind.vaccinationRecommended => 'Impfung für ${n.childName}',
      _ => '${n.subject} für ${n.childName}',
    };
    final body = switch (n.kind) {
      NotificationKind.examWindowOpens => 'Der empfohlene Zeitraum beginnt heute.',
      NotificationKind.examWindowEndsSoon => 'Der empfohlene Zeitraum endet in einer Woche.',
      NotificationKind.examAppointmentEve || NotificationKind.vaccinationAppointmentEve =>
        n.appointmentTime == null ? 'Morgen ist der Termin.' : 'Morgen um ${n.appointmentTime} Uhr ist der Termin.',
      NotificationKind.vaccinationRecommended => '${n.subject}: laut Impfkalender ab heute empfohlen.',
    };
    return (title: title, body: body);
  }
}
