import 'dart:io';

/// Gewählter Ordner für automatische Sicherungen (z. B. iCloud Drive,
/// Nextcloud, lokaler Speicher). Die App schreibt nur in diesen Ordner; das
/// Hochladen übernimmt die Cloud-App des Nutzers.
abstract interface class BackupFolder {
  /// `null` = noch kein Ordner gewählt.
  Future<BackupFolderInfo?> current();

  /// Systemdialog zur Ordnerwahl; `null` = abgebrochen.
  Future<BackupFolderInfo?> pick();

  /// Kopiert [source] als [name] in den Ordner (ersetzt eine gleichnamige Datei).
  Future<void> write(String name, File source);

  Future<List<BackupFolderEntry>> list();

  Future<void> delete(String name);

  /// Ordner vergessen und die Berechtigung zurückgeben.
  Future<void> clear();

  /// Systemdialog zur Auswahl einer Sicherungsdatei; liefert eine lokale Kopie.
  Future<File?> pickBackupFile();
}

class BackupFolderInfo {
  const new(this.name);

  /// Anzeigename, z. B. „U-Heft“ oder „iCloud Drive › Familie“.
  final String name;
}

class BackupFolderEntry {
  const new(this.name, this.size);

  final String name;
  final int size;
}

/// Ordner nicht (mehr) erreichbar – z. B. Berechtigung entzogen oder gelöscht.
class BackupFolderUnavailableException implements Exception {
  const new([this.detail]);

  final String? detail;

  @override
  String toString() => 'BackupFolderUnavailableException: ${detail ?? ''}';
}
