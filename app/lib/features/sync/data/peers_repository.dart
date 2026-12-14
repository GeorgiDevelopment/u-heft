import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/security/key_store.dart';

/// Ein gekoppeltes Handy.
@immutable
class Peer {
  const new({
    required this.id,
    required this.name,
    required this.publicKey,
    this.lastSyncAt,
    this.hosts = const [],
    this.port,
  });

  factory fromJson(Map<String, dynamic> json) => Peer(
    id: json['id'] as String,
    name: json['name'] as String,
    publicKey: base64Decode(json['publicKey'] as String),
    lastSyncAt: json['lastSyncAt'] == null ? null : DateTime.parse(json['lastSyncAt'] as String),
    hosts: ((json['hosts'] as List<dynamic>?) ?? const []).cast<String>(),
    port: json['port'] as int?,
  );

  /// Geräte-ID (wie in den HLC-Zeitstempeln).
  final String id;
  final String name;

  /// Statischer X25519-Schlüssel – nur wer ihn hat, kommt beim Abgleich durch.
  final List<int> publicKey;
  final DateTime? lastSyncAt;

  /// Zuletzt bekannte Adressen im lokalen Netz – für Netze, in denen die Gerätesuche nicht durchkommt.
  final List<String> hosts;
  final int? port;

  Peer copyWith({String? name, DateTime? lastSyncAt, List<String>? hosts, int? port}) => Peer(
    id: id,
    name: name ?? this.name,
    publicKey: publicKey,
    lastSyncAt: lastSyncAt ?? this.lastSyncAt,
    hosts: hosts ?? this.hosts,
    port: port ?? this.port,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'publicKey': base64Encode(publicKey),
    'lastSyncAt': ?lastSyncAt?.toUtc().toIso8601String(),
    if (hosts.isNotEmpty) 'hosts': hosts,
    'port': ?port,
  };
}

/// Gekoppelte Handys – im Schlüsselbund, nicht in der Datenbank: Sie gehören zu diesem Gerät und kommen mit keiner
/// Sicherung mit.
class PeersRepository {
  new(this._keys);

  final KeyStore _keys;

  Future<List<Peer>> all() async {
    final raw = await _keys.syncPeers();
    if (raw == null) return const [];
    return [for (final p in (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>()) Peer.fromJson(p)];
  }

  Future<Peer?> byId(String id) async => (await all()).where((p) => p.id == id).firstOrNull;

  Future<void> put(Peer peer) async {
    final peers = [
      for (final p in await all())
        if (p.id != peer.id) p,
      peer,
    ];
    await _keys.writeSyncPeers(jsonEncode([for (final p in peers) p.toJson()]));
  }

  Future<void> remove(String id) async {
    final peers = [
      for (final p in await all())
        if (p.id != id) p,
    ];
    await _keys.writeSyncPeers(jsonEncode([for (final p in peers) p.toJson()]));
  }
}

final peersRepositoryProvider = Provider<PeersRepository>(
  (ref) => PeersRepository(ref.watch(appEnvironmentProvider).keys),
);
