import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uheft/core/backup/backup_folder.dart';
import 'package:uheft/core/backup/backup_lock.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/features/backup/application/backup_service.dart';
import 'package:uheft/features/backup/application/restore_service.dart';
import 'package:uheft/features/backup/domain/backup_status.dart';

/// App-Version für das Manifest der Sicherung – in Tests überschreibbar.
final appVersionProvider = Provider<Future<String> Function()>(
  (ref) => () async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version}+${info.buildNumber}';
  },
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    env: ref.watch(appEnvironmentProvider),
    folder: ref.watch(backupFolderProvider),
    lock: ref.watch(backupLockProvider),
    appVersion: ref.watch(appVersionProvider),
  ),
);

final restoreServiceProvider = Provider<RestoreService>((ref) {
  final env = ref.watch(appEnvironmentProvider);
  return RestoreService(paths: env.paths, keys: env.keys);
});

final backupStatusProvider = Provider<BackupStatus>(
  (ref) => BackupStatus.decode(ref.watch(textSettingProvider(AppSettings.backupStatus)).value),
);

/// Seit der letzten Sicherung nichts geändert – erklärt, warum „Letzte Sicherung“ stehen bleibt.
final backupUpToDateProvider = FutureProvider.autoDispose<bool>((ref) {
  ref.watch(backupStatusProvider);
  return ref.watch(backupServiceProvider).isUpToDate();
});

/// Gewählter Ordner – nach dem Wählen oder Vergessen neu laden (`ref.invalidate`).
final backupFolderInfoProvider = FutureProvider<BackupFolderInfo?>((ref) => ref.watch(backupFolderProvider).current());

/// Wiederherstellungscode eingerichtet – nach dem Speichern neu laden (`ref.invalidate`).
final recoveryCodeSetProvider = FutureProvider<bool>(
  (ref) async => await ref.watch(appEnvironmentProvider).keys.recoveryCode() != null,
);
