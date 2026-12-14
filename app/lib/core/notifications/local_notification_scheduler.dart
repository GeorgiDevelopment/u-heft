import 'dart:async';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/domain/reminders/notification_texts.dart';

/// [NotificationScheduler] über flutter_local_notifications. Zeitpunkte werden
/// als UTC übergeben – so braucht es keine Zeitzonen-Datenbank und kein
/// zusätzliches Plugin. Keine exakten Alarme: einige Minuten Spielraum
/// genügen für Erinnerungen und sparen Akku.
class LocalNotificationScheduler implements NotificationScheduler {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  bool _launchTaken = false;

  static const _channelId = 'reminders';

  @override
  Future<void> initialize() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        // Berechtigung erst, wenn Eltern Erinnerungen einschalten.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null) _taps.add(payload);
      },
    );
  }

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> takeLaunchPayload() async {
    if (_launchTaken) return null;
    _launchTaken = true;
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false ? details?.notificationResponse?.payload : null;
  }

  @override
  Future<bool> hasPermission() async {
    if (Platform.isAndroid) {
      return await _android?.areNotificationsEnabled() ?? false;
    }
    final options = await _ios?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) return await _android?.requestNotificationsPermission() ?? false;
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<List<PendingNotice>> pending() async => [
    for (final p in await _plugin.pendingNotificationRequests()) PendingNotice(p.id, p.payload),
  ];

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      NotificationTexts.channelName,
      channelDescription: NotificationTexts.channelDescription,
      // Auf dem gesperrten Bildschirm nur „U-Heft“, der Text erst nach dem Entsperren
      // (sofern die Systemeinstellung Inhalte nicht ohnehin erlaubt).
      visibility: NotificationVisibility.private,
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> schedule(NoticeRequest request) => _plugin.zonedSchedule(
    id: request.id,
    scheduledDate: tz.TZDateTime.from(request.fireAt.toUtc(), tz.UTC),
    notificationDetails: _details,
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    title: request.title,
    body: request.body,
    payload: request.payload,
  );

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> showNow({required int id, required String title, required String body}) =>
      _plugin.show(id: id, title: title, body: body, notificationDetails: _details);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
}
