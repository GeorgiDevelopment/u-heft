import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/sync/noise.dart';

/// Schlüssel der Datenbank und der Scan-Dateien – reisen (verschlüsselt mit dem
/// Wiederherstellungscode) in der Sicherung mit.
class DataKeys {
  new(this.db, this.files);

  /// Wirft [FormatException] bei unbrauchbarem Inhalt.
  factory fromJson(Map<String, Object?> json) {
    final db = json['db'];
    final files = json['files'];
    if (db is! String || files is! String) throw const FormatException('keys.json unvollständig');
    final keys = DataKeys(base64Decode(db), base64Decode(files));
    if (keys.db.length != 32 || keys.files.length != 32) throw const FormatException('keys.json: falsche Länge');
    return keys;
  }

  final Uint8List db;
  final Uint8List files;

  /// Passphrase für SQLite3MultipleCiphers.
  String get dbPassphrase => base64Url.encode(db);

  Map<String, Object?> toJson() => {'db': base64Encode(db), 'files': base64Encode(files)};
}

/// Verwaltet die Geräteschlüssel in Keychain (iOS) bzw. Keystore (Android).
/// Schlüssel landen nicht in Geräte-Backups; nur die eigene, mit dem
/// Wiederherstellungscode verschlüsselte Sicherung enthält sie.
class KeyStore {
  new([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device),
            // Niemals still zurücksetzen – sonst wäre die Datenbank unlesbar.
            aOptions: AndroidOptions(resetOnError: false),
          );

  final FlutterSecureStorage _storage;

  static const _dbKey = 'db_key_v1';
  static const _fileKey = 'file_key_v1';
  static const _deviceId = 'device_id_v1';
  static const _recoveryCode = 'backup_code_v1';
  static const _previous = '_prev';
  static const _syncStatic = 'sync_static_v1';
  static const _syncPeers = 'sync_peers_v1';

  /// Passphrase für die SQLite3MultipleCiphers-Datenbank.
  /// Gibt es schon einen Datenbankschlüssel? (Fehlt er bei vorhandener Datenbank,
  /// wurden die Daten ohne Schlüssel übertragen – siehe `DataKeysMissingException`.)
  Future<bool> hasDataKeys() async => await _storage.read(key: _dbKey) != null;

  Future<String> databaseKey() async => base64Url.encode(await _bytes(_dbKey));

  /// 256-bit-Schlüssel für verschlüsselte Scan-Dateien.
  Future<Uint8List> fileKey() => _bytes(_fileKey);

  /// Zufällige, nicht personenbezogene Geräte-ID für HLC-Zeitstempel.
  Future<String> deviceId() async {
    final existing = await _storage.read(key: _deviceId);
    if (existing != null) return existing;
    final id = _randomBytes(6).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _deviceId, value: id);
    return id;
  }

  Future<DataKeys> dataKeys() async => DataKeys(await _bytes(_dbKey), await _bytes(_fileKey));

  /// Übernimmt die Schlüssel einer wiederhergestellten Sicherung. Die
  /// Geräte-ID bleibt – sie gehört zum Gerät, nicht zu den Daten.
  Future<void> writeDataKeys(DataKeys keys) async {
    await _storage.write(key: _dbKey, value: base64Encode(keys.db));
    await _storage.write(key: _fileKey, value: base64Encode(keys.files));
  }

  /// Wiederherstellungscode für Sicherungen (`null` = noch nicht eingerichtet).
  Future<RecoveryCode?> recoveryCode() async {
    final raw = await _storage.read(key: _recoveryCode);
    return raw == null ? null : RecoveryCode.tryParse(raw);
  }

  Future<void> writeRecoveryCode(RecoveryCode code) => _storage.write(key: _recoveryCode, value: code.compact);

  Future<void> deleteRecoveryCode() => _storage.delete(key: _recoveryCode);

  /// Vor dem Austausch beim Wiederherstellen: bisherige Schlüssel und Code
  /// beiseitelegen, damit ein Abbruch zurückgerollt werden kann.
  Future<void> stashPreviousDataKeys() async {
    for (final key in [_dbKey, _fileKey, _recoveryCode]) {
      final value = await _storage.read(key: key);
      if (value == null) {
        await _storage.delete(key: '$key$_previous');
      } else {
        await _storage.write(key: '$key$_previous', value: value);
      }
    }
  }

  /// Zurückrollen: beiseitegelegte Schlüssel wieder einsetzen (falls vorhanden).
  Future<void> restorePreviousDataKeys() async {
    if (await _storage.read(key: '$_dbKey$_previous') == null) return;
    for (final key in [_dbKey, _fileKey, _recoveryCode]) {
      final value = await _storage.read(key: '$key$_previous');
      if (value == null) {
        await _storage.delete(key: key);
      } else {
        await _storage.write(key: key, value: value);
      }
    }
    await dropPreviousDataKeys();
  }

  Future<void> dropPreviousDataKeys() async {
    for (final key in [_dbKey, _fileKey, _recoveryCode]) {
      await _storage.delete(key: '$key$_previous');
    }
  }

  /// Statischer X25519-Schlüssel für den Familien-Sync – gehört zum Gerät, reist nie in einer Sicherung mit.
  Future<NoiseHandshakeKeys> syncStaticKey() async {
    final existing = await _storage.read(key: _syncStatic);
    if (existing != null) return await NoiseHandshakeKeys.fromPrivate(base64Decode(existing));
    final keys = await NoiseHandshakeKeys.generate();
    await _storage.write(key: _syncStatic, value: base64Encode(keys.private));
    return keys;
  }

  /// Gekoppelte Handys als JSON (`null` = keine).
  Future<String?> syncPeers() => _storage.read(key: _syncPeers);

  Future<void> writeSyncPeers(String json) => _storage.write(key: _syncPeers, value: json);

  /// Sync beenden: Partner und eigenen Schlüssel vergessen (beim nächsten Koppeln ein neuer).
  Future<void> deleteSyncKeys() async {
    await _storage.delete(key: _syncPeers);
    await _storage.delete(key: _syncStatic);
  }

  Future<Uint8List> _bytes(String key) async {
    final existing = await _storage.read(key: key);
    if (existing != null) return base64Decode(existing);
    final bytes = _randomBytes(32);
    await _storage.write(key: key, value: base64Encode(bytes));
    return bytes;
  }

  static Uint8List _randomBytes(int n) {
    final rnd = Random.secure();
    return Uint8List.fromList(List.generate(n, (_) => rnd.nextInt(256)));
  }
}
