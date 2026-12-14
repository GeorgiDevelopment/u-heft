import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:uheft/core/backup/backup_crypto.dart';

/// Was beim Lesen einer Sicherung schiefgehen kann – jeweils mit einer Meldung
/// für Eltern.
sealed class BackupException implements Exception {
  const new();

  String get message;

  @override
  String toString() => message;
}

/// Die Sicherung ist mit einem Code geschützt, es wurde aber keiner angegeben.
class RecoveryCodeRequiredException extends BackupException {
  const new();

  @override
  String get message => 'Für diese Sicherung brauchst du den Wiederherstellungscode.';
}

class WrongRecoveryCodeException extends BackupException {
  const new();

  @override
  String get message => 'Der Wiederherstellungscode passt nicht zu dieser Sicherung.';
}

class CorruptBackupException extends BackupException {
  const new(this.detail);

  final String detail;

  @override
  String get message => 'Die Sicherungsdatei ist beschädigt oder unvollständig.';

  @override
  String toString() => 'CorruptBackupException: $detail';
}

class UnsupportedBackupVersionException extends BackupException {
  const new();

  @override
  String get message => 'Diese Sicherung stammt aus einer neueren App-Version. Bitte aktualisiere die App.';
}

/// Datenbank der Sicherung ist neuer als die App.
class BackupTooNewException extends BackupException {
  const new();

  @override
  String get message => 'Diese Sicherung stammt aus einer neueren App-Version. Bitte aktualisiere die App.';
}

/// Eintrag der Sicherung (Pfad innerhalb der Sicherung und Größe in Byte).
class BackupEntryInfo {
  const new(this.name, this.size);

  factory fromJson(Map<String, Object?> json) => BackupEntryInfo(json['name']! as String, json['size']! as int);

  final String name;
  final int size;

  Map<String, Object?> toJson() => {'name': name, 'size': size};
}

/// Klartext-Beschreibung der Sicherung – liegt verschlüsselt als erster
/// Eintrag in der Datei und erlaubt eine Vorschau vor dem Wiederherstellen.
class BackupManifest {
  const new({
    required this.createdAt,
    required this.appVersion,
    required this.schemaVersion,
    required this.childNames,
    required this.scanCount,
    this.entries = const [],
    this.missing = const [],
  });

  factory fromJson(Map<String, Object?> json) {
    if (json['format'] != BackupArchive.formatVersion) throw const UnsupportedBackupVersionException();
    return BackupManifest(
      createdAt: DateTime.parse(json['createdAt']! as String),
      appVersion: json['appVersion']! as String,
      schemaVersion: json['schemaVersion']! as int,
      childNames: (json['children']! as List).cast<String>(),
      scanCount: json['scans']! as int,
      entries: [for (final e in json['entries']! as List) BackupEntryInfo.fromJson((e as Map).cast())],
      missing: (json['missing'] as List? ?? const []).cast<String>(),
    );
  }

  final DateTime createdAt;
  final String appVersion;

  /// `user_version` der gesicherten Datenbank.
  final int schemaVersion;
  final List<String> childNames;
  final int scanCount;
  final List<BackupEntryInfo> entries;

  /// Dateien, die beim Sichern nicht mehr da waren (z. B. gerade gelöscht).
  final List<String> missing;

  BackupManifest _with(List<BackupEntryInfo> entries, List<String> missing) => BackupManifest(
    createdAt: createdAt,
    appVersion: appVersion,
    schemaVersion: schemaVersion,
    childNames: childNames,
    scanCount: scanCount,
    entries: entries,
    missing: missing,
  );

  Map<String, Object?> toJson() => {
    'format': BackupArchive.formatVersion,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'appVersion': appVersion,
    'schemaVersion': schemaVersion,
    'children': childNames,
    'scans': scanCount,
    'entries': [for (final e in entries) e.toJson()],
    'missing': missing,
  };
}

/// Datei oder Bytes, die in die Sicherung kommen. Bytes landen nie
/// unverschlüsselt auf der Festplatte (z. B. die Schlüssel).
class BackupSource {
  const new(this.name, File this.file) : data = null;
  const new bytes(this.name, Uint8List this.data) : file = null;

  final String name;
  final File? file;
  final Uint8List? data;

  bool get exists => data != null || file!.existsSync();
  int get size => data?.length ?? file!.lengthSync();
}

/// Sicherungsdatei im Format „UHB1“.
///
/// ```text
/// Header (32 Byte, Klartext): 'UHB1' | Version u16 | KDF u8 | AEAD u8 | Chunkgröße u32 | Salt 16 | reserviert u32
/// KDF: 1 = Wiederherstellungscode, 0 = ohne Code (auf ausdrücklichen Wunsch; fester, öffentlicher
///      Schlüssel – nur Integritätsschutz, wer die Datei hat, kann sie lesen)
/// Einträge: Manifest (JSON) · Dateien in Manifest-Reihenfolge · Abschluss (JSON mit SHA-256 je Datei)
/// Chunk:    u32 (Bit 31 = letzter Chunk, Rest = Länge) | Chiffretext | MAC 16
/// ```
///
/// Läuft streamend (rund zwei Chunks im Speicher) – Aufrufer verlagern die
/// Arbeit mit `Isolate.run` vom UI-Thread.
abstract final class BackupArchive {
  static const formatVersion = 1;
  static const fileExtension = 'uheft';
  static const _magic = [0x55, 0x48, 0x42, 0x31]; // UHB1
  static const _headerLength = 32;
  static const _kdfHkdfSha256 = 1;
  static const _kdfNone = 0;

  /// Schlüsselmaterial für Sicherungen ohne Code – bewusst öffentlich.
  static final _openSecret = utf8.encode('uheft-backup-v1/ohne-wiederherstellungscode');
  static const _aeadAes256Gcm = 1;
  static const defaultChunkSize = 1 << 20;
  static const _maxChunkSize = 16 << 20;
  static const _maxJson = 4 << 20;
  static const _lastFlag = 0x80000000;

  /// Nur diese Pfade dürfen in einer Sicherung stehen (kein `..`, keine fremden Orte).
  static final allowedName = RegExp(r'^(db/uheft\.sqlite|keys\.json|scans/[0-9A-Za-z_-]{1,80}\.uhf)$');

  /// [code] `null`: Sicherung ohne Wiederherstellungscode (siehe Header).
  static Future<void> write({
    required File out,
    required List<int>? code,
    required BackupManifest manifest,
    required List<BackupSource> sources,
    int chunkSize = defaultChunkSize,
    Random? random,
  }) async {
    final present = <BackupSource>[];
    final missing = <String>[];
    for (final s in sources) {
      if (!allowedName.hasMatch(s.name)) throw ArgumentError.value(s.name, 'name', 'nicht erlaubt');
      if (s.exists) {
        present.add(s);
      } else {
        missing.add(s.name);
      }
    }
    final full = manifest._with([for (final s in present) BackupEntryInfo(s.name, s.size)], missing);

    final rnd = random ?? Random.secure();
    final salt = List.generate(16, (_) => rnd.nextInt(256));
    final header = _header(chunkSize, salt, protected: code != null);
    final cipher = await BackupCipher.derive(code: code ?? _openSecret, salt: salt, header: header);

    final raf = await out.open(mode: FileMode.write);
    try {
      await raf.writeFrom(header);
      var entry = 0;
      Future<void> frame(List<int> clear, int chunk, {required bool last}) async {
        final sealed = await cipher.seal(clear, entry: entry, chunk: chunk, last: last);
        final length = ByteData(4)..setUint32(0, (sealed.length - BackupCipher.macLength) | (last ? _lastFlag : 0));
        await raf.writeFrom(length.buffer.asUint8List());
        await raf.writeFrom(sealed);
      }

      Future<void> bytesEntry(List<int> bytes) async {
        final chunks = max(1, (bytes.length / chunkSize).ceil());
        for (var c = 0; c < chunks; c++) {
          final end = min(bytes.length, (c + 1) * chunkSize);
          await frame(bytes.sublist(c * chunkSize, end), c, last: c == chunks - 1);
        }
        entry++;
      }

      await bytesEntry(utf8.encode(jsonEncode(full.toJson())));
      final hashes = <String, String>{};
      for (final (i, s) in present.indexed) {
        final size = full.entries[i].size;
        final sink = Sha256().newHashSink();
        final data = s.data;
        final input = data == null ? await s.file!.open() : null;
        try {
          final chunks = max(1, (size / chunkSize).ceil());
          for (var c = 0; c < chunks; c++) {
            final length = min(chunkSize, size - c * chunkSize);
            final clear = data == null
                ? await input!.read(length)
                : Uint8List.sublistView(data, c * chunkSize, c * chunkSize + length);
            if (clear.length != length) throw FileSystemException('Datei hat sich beim Sichern geändert', s.name);
            sink.add(clear);
            await frame(clear, c, last: c == chunks - 1);
          }
        } finally {
          await input?.close();
        }
        sink.close();
        hashes[s.name] = _hex((await sink.hash()).bytes);
        entry++;
      }
      await bytesEntry(utf8.encode(jsonEncode({'count': present.length, 'sha256': hashes})));
    } finally {
      await raf.close();
    }
  }

  /// Ist die Datei mit einem Wiederherstellungscode geschützt? Liest nur den Header.
  static Future<bool> isProtected(File file) async {
    final raf = await file.open();
    try {
      return _kdfOf(await raf.read(_headerLength)) == _kdfHkdfSha256;
    } finally {
      await raf.close();
    }
  }

  /// Liest nur die Beschreibung – prüft dabei den Code ([code] `null`: Sicherung ohne Code).
  static Future<BackupManifest> readManifest(File file, List<int>? code) async {
    final reader = await _Reader.open(file, code);
    try {
      return await reader.manifest();
    } finally {
      await reader.close();
    }
  }

  /// Entpackt alle Einträge nach [target] und prüft Vollständigkeit und Prüfsummen.
  static Future<BackupManifest> extract(File file, List<int>? code, Directory target) async =>
      (await extractKeeping(file, code, target, const {})).$1;

  /// Wie [extract], aber die Einträge in [inMemory] (z. B. `keys.json`) landen nie auf
  /// der Platte, sondern kommen als Bytes zurück.
  static Future<(BackupManifest, Map<String, List<int>>)> extractKeeping(
    File file,
    List<int>? code,
    Directory target,
    Set<String> inMemory,
  ) async {
    final reader = await _Reader.open(file, code);
    try {
      final manifest = await reader.manifest();
      final names = manifest.entries.map((e) => e.name).toList();
      if (names.toSet().length != names.length || !names.every(allowedName.hasMatch)) {
        throw const CorruptBackupException('unzulässige Einträge');
      }
      final hashes = <String, String>{};
      final kept = <String, List<int>>{};
      for (final e in manifest.entries) {
        if (inMemory.contains(e.name)) {
          final bytes = await reader.entryBytes();
          if (bytes.length != e.size) throw CorruptBackupException('Größe ${e.name}');
          kept[e.name] = bytes;
          hashes[e.name] = _hex((await Sha256().hash(bytes)).bytes);
          continue;
        }
        final out = File(p.join(target.path, e.name));
        await out.parent.create(recursive: true);
        hashes[e.name] = await reader.entryToFile(out, e.size);
      }
      final trailer = await reader.json();
      final expected = trailer['sha256'];
      if (expected is! Map || trailer['count'] != manifest.entries.length || expected.length != hashes.length) {
        throw const CorruptBackupException('Anzahl der Einträge passt nicht');
      }
      for (final MapEntry(:key, :value) in hashes.entries) {
        if (expected[key] != value) throw CorruptBackupException('Prüfsumme $key');
      }
      await reader.expectEnd();
      return (manifest, kept);
    } finally {
      await reader.close();
    }
  }

  /// Schlüsselableitung laut Header; prüft dabei Kennung und Version.
  static int _kdfOf(List<int> header) {
    if (header.length < _headerLength || !_Reader._startsWith(header, _magic)) {
      throw const CorruptBackupException('keine U-Heft-Sicherung');
    }
    final data = ByteData.sublistView(Uint8List.fromList(header));
    final kdf = data.getUint8(6);
    if (data.getUint16(4) != formatVersion ||
        (kdf != _kdfHkdfSha256 && kdf != _kdfNone) ||
        data.getUint8(7) != _aeadAes256Gcm) {
      throw const UnsupportedBackupVersionException();
    }
    return kdf;
  }

  static List<int> _header(int chunkSize, List<int> salt, {required bool protected}) {
    final data = ByteData(_headerLength)
      ..setUint16(4, formatVersion)
      ..setUint8(6, protected ? _kdfHkdfSha256 : _kdfNone)
      ..setUint8(7, _aeadAes256Gcm)
      ..setUint32(8, chunkSize);
    final bytes = data.buffer.asUint8List()
      ..setAll(0, _magic)
      ..setAll(12, salt);
    return bytes;
  }
}

class _Reader {
  new(this._raf, this._length, this._cipher);

  static Future<_Reader> open(File file, List<int>? code) async {
    final raf = await file.open();
    try {
      final length = await raf.length();
      final header = await raf.read(BackupArchive._headerLength);
      final protected = BackupArchive._kdfOf(header) == BackupArchive._kdfHkdfSha256;
      if (protected && code == null) throw const RecoveryCodeRequiredException();
      final chunkSize = ByteData.sublistView(header).getUint32(8);
      if (chunkSize == 0 || chunkSize > BackupArchive._maxChunkSize) throw const CorruptBackupException('Chunkgröße');
      // Ohne Code gilt der öffentliche Schlüssel – ein trotzdem eingegebener Code spielt keine Rolle.
      final secret = protected ? code! : BackupArchive._openSecret;
      final cipher = await BackupCipher.derive(code: secret, salt: header.sublist(12, 28), header: header);
      return _Reader(raf, length, cipher).._chunkSize = chunkSize;
    } on Object {
      await raf.close();
      rethrow;
    }
  }

  final RandomAccessFile _raf;
  final int _length;
  final BackupCipher _cipher;
  late final int _chunkSize;
  int _entry = 0;

  Future<BackupManifest> manifest() async {
    final Map<String, Object?> json;
    try {
      json = await this.json();
    } on CorruptBackupException catch (e) {
      // Der allererste Chunk scheitert an der Authentifizierung: falscher Code.
      if (e.detail == _authFailed(0, 0)) throw const WrongRecoveryCodeException();
      rethrow;
    }
    try {
      return BackupManifest.fromJson(json);
    } on BackupException {
      rethrow;
    } on Object catch (e) {
      throw CorruptBackupException('Manifest: $e');
    }
  }

  /// Nächster Eintrag als JSON-Objekt.
  Future<Map<String, Object?>> json() async {
    final bytes = await entryBytes();
    try {
      final value = jsonDecode(utf8.decode(bytes));
      if (value is Map<String, Object?>) return value;
    } on FormatException {
      // unten
    }
    throw const CorruptBackupException('kein gültiges JSON');
  }

  Future<List<int>> entryBytes() async {
    final out = BytesBuilder(copy: false);
    await _entryChunks((clear) async {
      out.add(clear);
      if (out.length > BackupArchive._maxJson) throw const CorruptBackupException('Eintrag zu groß');
    });
    return out.takeBytes();
  }

  /// Schreibt den nächsten Eintrag nach [file] und liefert dessen SHA-256 (hex).
  Future<String> entryToFile(File file, int expectedSize) async {
    final sink = Sha256().newHashSink();
    final out = await file.open(mode: FileMode.write);
    var size = 0;
    try {
      await _entryChunks((clear) async {
        size += clear.length;
        if (size > expectedSize) throw const CorruptBackupException('Eintrag größer als angegeben');
        sink.add(clear);
        await out.writeFrom(clear);
      });
    } finally {
      await out.close();
    }
    if (size != expectedSize) throw const CorruptBackupException('Eintrag kleiner als angegeben');
    sink.close();
    return _hex((await sink.hash()).bytes);
  }

  Future<void> expectEnd() async {
    if (await _raf.position() != _length) throw const CorruptBackupException('Daten nach dem Abschluss');
  }

  Future<void> close() => _raf.close();

  Future<void> _entryChunks(Future<void> Function(List<int> clear) onChunk) async {
    final entry = _entry++;
    for (var chunk = 0; ; chunk++) {
      final head = await _raf.read(4);
      if (head.length < 4) throw const CorruptBackupException('Datei endet vorzeitig');
      final word = ByteData.sublistView(head).getUint32(0);
      final last = word & BackupArchive._lastFlag != 0;
      final length = word & ~BackupArchive._lastFlag;
      if (length > _chunkSize) throw const CorruptBackupException('Chunk zu groß');
      final sealed = await _raf.read(length + BackupCipher.macLength);
      if (sealed.length < length + BackupCipher.macLength) throw const CorruptBackupException('Datei endet vorzeitig');
      final List<int> clear;
      try {
        clear = await _cipher.open(sealed, entry: entry, chunk: chunk, last: last);
      } on SecretBoxAuthenticationError {
        throw CorruptBackupException(_authFailed(entry, chunk));
      }
      await onChunk(clear);
      if (last) return;
    }
  }

  static String _authFailed(int entry, int chunk) => 'Authentifizierung $entry/$chunk';

  static bool _startsWith(List<int> bytes, List<int> prefix) {
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[i] != prefix[i]) return false;
    }
    return true;
  }
}

String _hex(List<int> bytes) => bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
