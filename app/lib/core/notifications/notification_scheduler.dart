import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Eine geplante lokale Benachrichtigung.
class NoticeRequest {
  const new({required this.id, required this.fireAt, required this.title, required this.body, required this.payload});

  final int id;

  /// Ortszeit.
  final DateTime fireAt;
  final String title;
  final String body;

  /// Wird beim Antippen zurückgegeben.
  final String payload;
}

class PendingNotice {
  const new(this.id, this.payload);

  final int id;
  final String? payload;
}

/// Lokale Benachrichtigungen des Betriebssystems – ohne Server, ohne Netzwerk.
abstract interface class NotificationScheduler {
  Future<void> initialize();

  /// Antippen, während die App läuft.
  Stream<String> get taps;

  /// Antippen, das die App gestartet hat (nur einmal geliefert).
  Future<String?> takeLaunchPayload();

  Future<bool> hasPermission();

  /// Systemdialog; `true` = erlaubt.
  Future<bool> requestPermission();

  /// Noch nicht ausgelöste Benachrichtigungen.
  Future<List<PendingNotice>> pending();

  Future<void> schedule(NoticeRequest request);

  Future<void> cancel(int id);

  /// Sofort anzeigen (Test aus den Einstellungen).
  Future<void> showNow({required int id, required String title, required String body});
}

/// Wird in `main.dart` gesetzt (überdauert Neustarts der Oberfläche).
final notificationSchedulerProvider = Provider<NotificationScheduler>(
  (ref) => throw UnimplementedError('override in main'),
);
