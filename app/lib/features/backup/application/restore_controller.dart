import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/backup/backup_archive.dart';
import 'package:uheft/core/backup/backup_folder.dart';
import 'package:uheft/core/backup/backup_lock.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/settings/app_settings.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';

class RestoreState {
  const new({this.file, this.preview, this.code, this.busy = false, this.error, this.protected = true});

  final File? file;

  /// Die gewählte Sicherung ist mit einem Wiederherstellungscode geschützt.
  final bool protected;

  /// Beschreibung der Sicherung – erst nach erfolgreicher Code-Prüfung.
  final BackupManifest? preview;
  final RecoveryCode? code;
  final bool busy;
  final String? error;
}

/// Ablauf „Aus Sicherung wiederherstellen“: Datei wählen → Code prüfen →
/// Vorschau → entpacken und prüfen → Neustart mit Austausch.
class RestoreController extends Notifier<RestoreState> {
  @override
  RestoreState build() => const RestoreState();

  Future<void> pickFile() async {
    state = const RestoreState(busy: true);
    try {
      final file = await ref.read(backupFolderProvider).pickBackupFile();
      if (file == null) {
        state = const RestoreState();
        return;
      }
      if (await ref.read(restoreServiceProvider).needsCode(file)) {
        state = RestoreState(file: file);
        return;
      }
      // Ohne Code: gleich die Vorschau zeigen.
      final preview = await ref.read(restoreServiceProvider).inspect(file, null);
      state = RestoreState(file: file, preview: preview, protected: false);
    } on Object catch (e) {
      state = RestoreState(error: _message(e));
    }
  }

  Future<void> check(String input) async {
    final file = state.file;
    if (file == null) return;
    final code = RecoveryCode.tryParse(input);
    if (code == null) {
      state = RestoreState(
        file: file,
        error: 'Der Code hat ${RecoveryCode.length} Zeichen (Buchstaben und Ziffern, ohne I, L, O, U).',
      );
      return;
    }
    state = RestoreState(file: file, busy: true);
    try {
      final preview = await ref.read(restoreServiceProvider).inspect(file, code);
      state = RestoreState(file: file, preview: preview, code: code);
    } on Object catch (e) {
      state = RestoreState(file: file, error: _message(e));
    }
  }

  /// Ersetzt alle Daten. Danach startet die Oberfläche neu – dieser Controller
  /// existiert dann nicht mehr.
  Future<void> restore() async {
    final file = state.file;
    final code = state.code;
    final preview = state.preview;
    final protected = state.protected;
    if (file == null || (protected && code == null) || preview == null) return;
    state = RestoreState(file: file, preview: preview, code: code, protected: protected, busy: true);
    final service = ref.read(restoreServiceProvider);
    final restart = ref.read(appRestartProvider);
    final lock = ref.read(backupLockProvider);
    final appLock = AppSettings.appLock.decode(await ref.read(settingsDaoProvider).read(AppSettings.appLock.key));
    try {
      await lock.run(() async {
        final staged = await service.stage(file, code, keepAppLock: appLock);
        // Nur Dienst und entpackte Sicherung mitnehmen, nicht `ref`: der Scope
        // wird beim Neustart abgebaut.
        await restart((_) => service.commit(staged));
      });
    } on Object catch (e) {
      if (ref.mounted) {
        state = RestoreState(file: file, preview: preview, code: code, protected: protected, error: _message(e));
      }
    }
  }

  static String _message(Object e) => switch (e) {
    BackupException(:final message) => message,
    BackupFolderUnavailableException() => 'Die Datei konnte nicht geöffnet werden.',
    FileSystemException(:final osError) when osError?.errorCode == 28 => 'Auf dem Gerät ist nicht genug Speicher frei.',
    FileSystemException() => 'Die Datei konnte nicht gelesen werden.',
    _ => 'Das hat nicht geklappt. Bitte versuche es noch einmal.',
  };
}

final restoreControllerProvider = NotifierProvider.autoDispose<RestoreController, RestoreState>(RestoreController.new);
