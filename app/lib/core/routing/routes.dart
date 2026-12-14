/// Alle Ziele der App an einer Stelle – keine Pfade als Strings in den Features.
abstract final class Routes {
  static const onboarding = '/onboarding';
  static const overview = '/overview';
  static const exams = '/exams';
  static const growth = '/growth';
  static const more = '/more';
  static const childNew = '/child/new';
  static const stool = '/stool';
  static const teeth = '/teeth';
  static const card = '/card';
  static const settings = '/settings';
  static const about = '/about';
  static const vaccinations = '/vaccinations';
  static const restore = '/restore';

  /// Familien-Sync verwalten; Gerät einladen (QR zeigen); nach dem Scannen auf die Freigabe warten.
  static const familySync = '/settings/family';
  static const familyInvite = '/settings/family/invite';
  static const familyJoin = '/settings/family/join';

  /// Vorsorge mit dem Filter „Impfungen“.
  static const vaccinationCalendar = '/exams?filter=vaccinations';

  /// Vorsorge mit Filter ([filter]: Name aus `TimelineFilter`, z. B. `dental`).
  static String examsFiltered(String filter) => _with(exams, {'filter': filter});

  /// Untersuchung; [tab]: 0 = Ergebnis, 1 = Vorbereitung, 2 = Heftseiten.
  static String exam(String examId, {int? tab}) => _with('/exam/$examId', {'tab': ?tab?.toString()});

  static String examEdit(String examId) => '/exam/$examId/edit';

  static String childEdit(String childId) => '/child/$childId/edit';

  static String vaccinationEdit(String id) => '/vaccinations/$id';

  /// Impfungen eintragen. [vaccines]: vorausgewählte Impfstoff-IDs (sonst die jetzt empfohlenen),
  /// [visitId]: dieser geplante Impftermin ist damit erledigt.
  static String vaccinationNew({Iterable<String>? vaccines, DateTime? date, String? visitId}) => _with(
    '/vaccinations/new',
    {'v': ?vaccines?.join(','), 'date': ?date?.toIso8601String().substring(0, 10), 'visit': ?visitId},
  );

  /// Wiederherstellungscode erzeugen; [replace]: es gibt schon einen.
  static String backupCode({bool replace = false}) =>
      _with('/settings/backup-code', {'replace': ?(replace ? '1' : null)});

  static String scan({String? examId, bool onboarding = false}) =>
      _with('/scan', {'exam': ?examId, 'onboarding': ?(onboarding ? '1' : null)});

  static String notes({String? examId}) => _with('/notes', {'exam': ?examId});

  static String _with(String path, Map<String, String> query) =>
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();
}
