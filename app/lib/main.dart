import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app_root.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/notifications/local_notification_scheduler.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/security/key_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Im Release nichts ins Systemprotokoll (Fehlertexte enthalten Pfade und Details).
  if (kReleaseMode) debugPrint = (message, {wrapWidth}) {};
  registerNativeLicenses();
  await initializeDateFormatting('de');
  final notifications = LocalNotificationScheduler();
  try {
    await notifications.initialize();
  } on Object catch (e) {
    debugPrint('Benachrichtigungen nicht verfügbar: $e');
  }
  runApp(
    AppRoot(
      open: () async => await Bootstrap(await AppPaths.resolve(), KeyStore()).open(),
      discardData: () async => await (await AppPaths.resolve()).discardData(),
      overrides: [notificationSchedulerProvider.overrideWithValue(notifications)],
    ),
  );
}

/// Native Bestandteile und Daten erscheinen nicht automatisch unter „Open-Source-Lizenzen“.
void registerNativeLicenses() {
  LicenseRegistry.addLicense(
    () => Stream.fromIterable([
      const LicenseEntryWithLineBreaks(
        ['PaddleOCR (PP-OCRv5 Modelle, Android)'],
        'Copyright (c) PaddlePaddle Authors. Lizenziert unter der Apache License, Version 2.0 '
        '(https://www.apache.org/licenses/LICENSE-2.0).',
      ),
      const LicenseEntryWithLineBreaks(
        ['ONNX Runtime (Android)'],
        'Copyright (c) Microsoft Corporation. Lizenziert unter der MIT License '
        '(https://github.com/microsoft/onnxruntime/blob/main/LICENSE).',
      ),
    ]),
  );
}
