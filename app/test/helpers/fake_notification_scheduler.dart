import 'dart:async';

import 'package:uheft/core/notifications/notification_scheduler.dart';

/// Benachrichtigungen im Speicher; Berechtigung und Antippen steuerbar.
class FakeNotificationScheduler implements NotificationScheduler {
  new({this.permission = false, this.grantOnRequest = true});

  bool permission;
  bool grantOnRequest;
  int requests = 0;
  String? launchPayload;
  final scheduled = <int, NoticeRequest>{};
  final cancelled = <int>[];
  final shown = <String>[];
  int scheduleCalls = 0;
  final _taps = StreamController<String>.broadcast();

  void tap(String payload) => _taps.add(payload);

  @override
  Future<void> initialize() async {}

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> takeLaunchPayload() async {
    final p = launchPayload;
    launchPayload = null;
    return p;
  }

  @override
  Future<bool> hasPermission() async => permission;

  @override
  Future<bool> requestPermission() async {
    requests++;
    return permission = grantOnRequest;
  }

  @override
  Future<List<PendingNotice>> pending() async => [for (final r in scheduled.values) PendingNotice(r.id, r.payload)];

  @override
  Future<void> schedule(NoticeRequest request) async {
    scheduleCalls++;
    scheduled[request.id] = request;
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    cancelled.add(id);
  }

  @override
  Future<void> showNow({required int id, required String title, required String body}) async => shown.add(body);
}
