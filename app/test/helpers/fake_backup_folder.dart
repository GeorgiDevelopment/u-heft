import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:uheft/core/backup/backup_folder.dart';

/// Ordner für Sicherungen auf einem Temp-Verzeichnis.
class FakeBackupFolder implements BackupFolder {
  new(this.dir, {this.chosen = true, this.name = 'Testordner'});

  final Directory dir;
  final String name;
  bool chosen;

  /// Simuliert eine entzogene Berechtigung.
  bool unavailable = false;

  /// Simuliert einen Fehler schon beim Nachsehen des Ordners (z. B. Bookmark nicht auflösbar).
  bool throwOnCurrent = false;

  /// Ergebnis von [pickBackupFile].
  File? fileToImport;

  @override
  Future<BackupFolderInfo?> current() async {
    if (throwOnCurrent) throw const BackupFolderUnavailableException('Test');
    return chosen ? BackupFolderInfo(name) : null;
  }

  @override
  Future<BackupFolderInfo?> pick() async {
    chosen = true;
    unavailable = false;
    return await current();
  }

  @override
  Future<void> write(String name, File source) async {
    if (unavailable) throw const BackupFolderUnavailableException('Test');
    await dir.create(recursive: true);
    await source.copy(p.join(dir.path, name));
  }

  @override
  Future<List<BackupFolderEntry>> list() async => [
    if (dir.existsSync())
      for (final f in dir.listSync().whereType<File>()) BackupFolderEntry(p.basename(f.path), f.lengthSync()),
  ];

  List<String> get names =>
      [for (final e in dir.existsSync() ? dir.listSync() : <FileSystemEntity>[]) p.basename(e.path)]..sort();

  @override
  Future<void> delete(String name) => File(p.join(dir.path, name)).delete();

  @override
  Future<void> clear() async => chosen = false;

  @override
  Future<File?> pickBackupFile() async => fileToImport;
}
