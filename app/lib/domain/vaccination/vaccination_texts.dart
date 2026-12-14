// Alle Formulierungen rund um Impfungen an einer Stelle – für die fachliche
// Prüfung. Grundsatz: Die App gibt den Impfkalender wieder und bewertet nicht.
// Neutral („empfohlen ab …“, „kann nachgeholt werden“), nie „überfällig“,
// keine Aufforderungen, keine Aussagen zu Gegenanzeigen.
//
// Benennung wie bei Untersuchungen: Der Titel sagt, was ansteht („6-fach · 2. Impfung“, „Impfungen“), der Termin
// steht als eigene Angabe daneben. „Impftermin“ gibt es nur als Feld aus dem gelben Heft ([heftNextAppointment]).
import 'package:uheft/domain/catalog/exam_catalog.dart';
import 'package:uheft/domain/time/age.dart';
import 'package:uheft/domain/time/format.dart';
import 'package:uheft/domain/vaccination/vaccination_schedule.dart';

abstract final class VaccinationTexts {
  static const title = 'Impfungen';

  /// „Impfung“ bzw. „Impfungen“.
  static String word(int count) => count == 1 ? 'Impfung' : 'Impfungen';

  static const disclaimer =
      'Maßgeblich sind dein Impfausweis und deine Kinderarztpraxis. Die App zeigt den allgemeinen Impfkalender – '
      'ob und wann geimpft wird, besprecht ihr in der Praxis.';
  static const emptyHint =
      'Trage die Impfungen aus dem Impfausweis ein. Dann siehst du, was laut Impfkalender als Nächstes empfohlen ist.';
  static const featureSwitch = 'Impfungen mitführen';
  static const featureSwitchHint = 'Impfkalender der STIKO und eigene Einträge aus dem Impfausweis';
  static const featureOffHint = 'Deine Einträge bleiben gespeichert, wenn du die Funktion ausschaltest.';
  static const measlesSwitch = 'Masernschutz auf der Teilnahmekarte';
  static const measlesSwitchHint = 'Zeigt die eingetragenen Masern-Impfungen (z. B. für die Kita).';
  static const measlesCardNote =
      'Selbst eingetragen. Nachweis nach § 20 Abs. 9 Infektionsschutzgesetz ist der Impfausweis oder ein '
      'ärztliches Zeugnis.';
  static const prophylaxisLabel = 'Antikörper-Prophylaxe';

  static String status(DoseState d) => switch (d.status) {
    DoseStatus.done => 'Durchgeführt am ${formatDate(d.date!)}',
    DoseStatus.due => d.until == null ? 'Laut Impfkalender jetzt empfohlen' : 'Empfohlen bis ${formatDate(d.until!)}',
    DoseStatus.upcoming => 'Empfohlen ab ${formatDate(d.from!)}',
    DoseStatus.catchUp =>
      d.until == null ? 'Kann nachgeholt werden' : 'Kann bis ${formatDate(d.until!)} nachgeholt werden',
    DoseStatus.later => d.from == null ? 'Später' : 'Ab ${formatDate(d.from!)}',
    DoseStatus.closed => 'Laut Impfkalender nicht mehr vorgesehen',
  };

  static String chip(DoseStatus s) => switch (s) {
    DoseStatus.done => 'Eingetragen',
    DoseStatus.due => 'Jetzt empfohlen',
    DoseStatus.upcoming => 'Bald',
    DoseStatus.catchUp => 'Nachholbar',
    DoseStatus.later => 'Später',
    DoseStatus.closed => 'Nicht mehr vorgesehen',
  };

  /// Kurzform für die Übersicht, z. B. „6-fach · 2. Impfung“.
  static String reminderTitle(SeriesStatus s) =>
      s.series.doses.length == 1 ? s.series.title : '${s.series.title} · ${s.next?.spec.label ?? ''}';

  /// Kurzform einer Dosis in Listen, z. B. „6-fach (2.)“.
  static String doseShort(SeriesDose d) =>
      d.series.series.doses.length == 1 ? d.series.series.title : '${d.series.series.title} (${d.dose.number}.)';

  static String doseList(Iterable<SeriesDose> doses) => doses.map(doseShort).join(' · ');

  /// Alter für Gruppentitel: „nach der Geburt“, „6 Wochen“, „2 Monate“, „5 Jahre“.
  static String ageAt(DateTime birth, DateTime at) {
    final age = Age.at(birth, at);
    final months = age.totalMonths;
    if (months == 0 || (months < 3 && age.days != 0)) {
      final weeks = daysBetween(birth, at) ~/ 7;
      return weeks <= 1 ? 'nach der Geburt' : '$weeks Wochen';
    }
    if (months < 24) return months == 1 ? '1 Monat' : '$months Monate';
    return '${age.years} Jahre';
  }

  /// Titel einer Gruppe in der Zeitleiste.
  static String groupTitle(VaccinationGroup g, DateTime birth) {
    final name = word(g.doses.length);
    return switch (g.kind) {
      VaccinationGroupKind.done => '$name am ${formatDate(g.date)}',
      VaccinationGroupKind.planned || VaccinationGroupKind.open => '$name · ${ageAt(birth, g.date)}',
    };
  }

  /// Titel in der Übersicht, z. B. „6-fach · 2. Impfung“ oder „Impfungen“ (die Dosen stehen darunter).
  static String agendaTitle(List<SeriesDose> doses) {
    if (doses.length > 1) return word(doses.length);
    final d = doses.single;
    return d.series.series.doses.length == 1
        ? d.series.series.title
        : '${d.series.series.title} · ${d.dose.spec.label}';
  }

  static String appointment(DateTime date, String? time) => 'Termin am ${formatAppointment(date, time)}';

  /// Titel des Termin-Sheets – wie „Termin U5“.
  static String appointmentTitle(int count) => 'Termin ${word(count)}';

  static const appointmentSaved = 'Termin gespeichert';
  static const appointmentRemoved = 'Termin entfernt';

  /// Termin ist vorbei – wie „Am … stattgefunden?“ bei Untersuchungen.
  static String resultQuestion(DateTime date) => 'Am ${formatDate(date)} geimpft?';

  static String notRecorded(int count) => '${word(count)} noch nicht eingetragen';

  static const sameDay = 'Am selben Tag';

  /// Hinweis, wenn am selben Tag eine Untersuchung ansteht, z. B. „Zusammen mit der U5“.
  static String togetherWith(ExamDefinition def) => 'Zusammen mit der ${def.title}';

  /// Gemeinsame Erinnerung, wenn am selben Tag eine Untersuchung ansteht, z. B. „U5 + Impfungen“.
  static String withExam(String examTitle) => '$examTitle + ${word(2)}';

  static const completedAsPlanned = 'Wie geplant geimpft';
  static const skip = 'Impfung auslassen';
  static const skipped = 'Ausgelassen';
  static const skippedHint =
      'Ihr habt euch entschieden, diese Impfung auszulassen. Die App weist nicht mehr darauf hin.';
  static const resume = 'Wieder aufnehmen';
  static const reschedule = 'Verschieben';
  static const recordSingle = 'Anders geimpft';
  static const cancelled = 'Entfällt';
  static const nextAppointment = 'Nächster Termin';

  /// Feld aus dem gelben Heft (Untersuchungsformular).
  static const heftNextAppointment = 'Nächster Impftermin';
  static const soon = 'Demnächst';
  static const later = 'Später';
  static const done = 'Erledigt';
  static const byDate = 'Nach Terminen';
  static const bySeries = 'Je Impfstoff';

  /// Rückmeldung nach dem Impftermin – wie bei Untersuchungen („U4 am … durchgeführt“).
  static String performed(int count, DateTime date) => '${word(count)} am ${formatDate(date)} durchgeführt';

  /// Fortschritt einer Serie, z. B. „1 von 3“.
  static String progress(int done, int total) => '$done von $total';

  static String calendarTitle(int count, String childName) => '${word(count)} – $childName';

  static const calendarDescription = 'Termin laut Impfkalender. Impfausweis mitnehmen.';
}
