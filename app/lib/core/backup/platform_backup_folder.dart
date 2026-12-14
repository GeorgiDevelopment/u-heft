import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/backup/backup_folder.dart';

/// Nativer Ordnerzugriff: Android-Speicherzugriffs-Framework
/// (`backup/BackupFolderHandler.kt`), iOS Dateien-App mit Bookmark
/// (`BackupFolderPlugin.swift`).
const _channel = MethodChannel('de.georgidevelopment.uheft/backup_folder');

final backupFolderProvider = Provider<BackupFolder>((ref) => const PlatformBackupFolder());

class PlatformBackupFolder implements BackupFolder {
  const new({this.timeout = const Duration(seconds: 30), this.writeTimeout = const Duration(minutes: 5)});

  /// Antwortet ein Speicheranbieter nicht (z. B. Cloud-App hängt), gilt der Ordner als nicht erreichbar – sonst
  /// bliebe die Sicherungssperre belegt und jede weitere automatische Sicherung fiele still aus.
  final Duration timeout;

  /// Für das Schreiben der Sicherungsdatei (kann bei Cloud-Anbietern dauern).
  final Duration writeTimeout;

  @override
  Future<BackupFolderInfo?> current() async => _info(await _call<Map<Object?, Object?>>('current', timeout: timeout));

  @override
  Future<BackupFolderInfo?> pick() async => _info(await _call<Map<Object?, Object?>>('pick'));

  @override
  Future<void> write(String name, File source) =>
      _call<void>('write', args: {'name': name, 'path': source.path}, timeout: writeTimeout);

  @override
  Future<List<BackupFolderEntry>> list() async => [
    for (final e in await _call<List<Object?>>('list', timeout: timeout) ?? const <Object?>[])
      if (e is Map) BackupFolderEntry(e['name']! as String, (e['size'] as num?)?.toInt() ?? 0),
  ];

  @override
  Future<void> delete(String name) => _call<void>('delete', args: {'name': name}, timeout: timeout);

  @override
  Future<void> clear() => _call<void>('clear', timeout: timeout);

  @override
  Future<File?> pickBackupFile() async {
    final path = await _call<String>('pickFile');
    return path == null ? null : File(path);
  }

  static BackupFolderInfo? _info(Map<Object?, Object?>? raw) =>
      raw == null ? null : BackupFolderInfo(raw['name'] as String? ?? 'Ordner');

  /// Ohne [timeout] (Auswahl durch den Nutzer) wird unbegrenzt gewartet.
  static Future<T?> _call<T>(String method, {Map<String, Object?>? args, Duration? timeout}) async {
    try {
      final call = _channel.invokeMethod<T>(method, args);
      return await (timeout == null ? call : call.timeout(timeout));
    } on TimeoutException {
      throw BackupFolderUnavailableException('Ordner antwortet nicht ($method)');
    } on PlatformException catch (e) {
      throw switch (e.code) {
        'unavailable' => BackupFolderUnavailableException(e.message),
        _ => FileSystemException(e.message ?? e.code),
      };
    } on MissingPluginException {
      throw const BackupFolderUnavailableException('Plattform ohne Ordnerzugriff');
    }
  }
}
