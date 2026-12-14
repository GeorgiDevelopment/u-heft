import 'dart:convert';

/// Warum die letzte automatische Sicherung nicht geklappt hat.
enum BackupProblem {
  folderUnavailable,
  storageFull,
  failed;

  String get message => switch (this) {
    folderUnavailable => 'Der Ordner für Sicherungen ist nicht mehr erreichbar. Bitte wähle ihn neu.',
    storageFull => 'Für die Sicherung ist nicht genug Speicher frei.',
    failed => 'Die Sicherung hat nicht geklappt. Die App versucht es später erneut.',
  };
}

/// Stand der automatischen Sicherung auf diesem Gerät.
class BackupStatus {
  const new({this.lastAt, this.marker, this.problem, this.problemAt});

  factory decode(String? raw) {
    if (raw == null) return const BackupStatus();
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return BackupStatus(
        lastAt: _date(json['lastAt']),
        marker: json['marker'] as String?,
        problem: BackupProblem.values.asNameMap()[json['problem']],
        problemAt: _date(json['problemAt']),
      );
    } on Object {
      return const BackupStatus();
    }
  }

  /// Zeitpunkt der letzten erfolgreichen Sicherung.
  final DateTime? lastAt;

  /// Datenstand der letzten erfolgreichen Sicherung.
  final String? marker;
  final BackupProblem? problem;
  final DateTime? problemAt;

  BackupStatus succeeded(DateTime at, String marker) => BackupStatus(lastAt: at, marker: marker);

  BackupStatus failed(BackupProblem problem, DateTime at) =>
      BackupStatus(lastAt: lastAt, marker: marker, problem: problem, problemAt: at);

  String encode() => jsonEncode({
    'lastAt': lastAt?.toUtc().toIso8601String(),
    'marker': marker,
    'problem': problem?.name,
    'problemAt': problemAt?.toUtc().toIso8601String(),
  });

  static DateTime? _date(Object? v) => v is String ? DateTime.parse(v).toLocal() : null;
}
