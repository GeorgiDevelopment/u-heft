import 'dart:async';
import 'dart:io';

import 'package:meta/meta.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/sync/sync_crypto.dart';
import 'package:uheft/core/sync/transport/local_network.dart';
import 'package:uheft/core/sync/transport/secure_channel.dart';
import 'package:uheft/features/sync/application/sync_session.dart';
import 'package:uheft/features/sync/data/peer_discovery.dart';
import 'package:uheft/features/sync/data/peers_repository.dart';

/// Jemand hat den QR-Code gescannt und wartet auf die Freigabe.
class PairRequest {
  new _(this.name, this._decision);

  final String name;
  final Completer<bool> _decision;

  void accept() => _decision.isCompleted ? null : _decision.complete(true);

  void reject() => _decision.isCompleted ? null : _decision.complete(false);
}

/// Was die Oberfläche über den Sync wissen muss.
@immutable
class SyncEngineState {
  const new({this.running = false, this.nearby = const {}, this.syncing = const {}, this.problem});

  final bool running;

  /// Gekoppelte Handys, die gerade im selben Netz sichtbar sind.
  final Set<String> nearby;
  final Set<String> syncing;

  /// Letzter Fehler, z. B. „beide Apps aktualisieren“.
  final String? problem;

  SyncEngineState copyWith({bool? running, Set<String>? nearby, Set<String>? syncing, String? problem}) =>
      SyncEngineState(
        running: running ?? this.running,
        nearby: nearby ?? this.nearby,
        syncing: syncing ?? this.syncing,
        problem: problem,
      );
}

/// Familien-Sync direkt zwischen den Handys – ohne Server:
///
/// - lauscht auf einem zufälligen TCP-Port, nur Verbindungen aus dem lokalen Netz;
/// - macht sich per Bonjour/NSD sichtbar und findet gekoppelte Handys;
/// - koppelt per QR-Code (Noise XXpsk3) und gleicht mit gekoppelten Handys ab (Noise KK, [SyncSession]).
///
/// Läuft nur im Vordergrund ([start]/[stop] aus dem App-Lebenszyklus).
class SyncEngine {
  new({
    required this.daos,
    required this.files,
    required this.keys,
    required this.peers,
    required this.discovery,
    this.bindAddress,
    this.preferredPort = defaultPort,
    Future<ByteLink> Function(String host, int port)? connect,
    DateTime Function()? now,
  }) : _connect = connect ?? SocketLink.connect,
       _now = now ?? DateTime.now;

  final Daos daos;
  final FileCrypto files;
  final KeyStore keys;
  final PeersRepository peers;
  final PeerDiscovery discovery;

  /// Nur für Tests (Loopback); sonst alle IPv4-Schnittstellen.
  final InternetAddress? bindAddress;

  /// Fester Port, damit gemerkte Adressen auch nach einem Neustart passen (belegt → zufälliger Port).
  final int preferredPort;
  static const defaultPort = 47123;
  final Future<ByteLink> Function(String host, int port) _connect;
  final DateTime Function() _now;

  static const inviteValidity = Duration(minutes: 5);

  final _state = StreamController<SyncEngineState>.broadcast();
  final _pairRequests = StreamController<PairRequest>.broadcast();
  final _completedPairings = StreamController<Peer>.broadcast();
  SyncEngineState _current = const SyncEngineState();
  ServerSocket? _server;
  StreamSubscription<NearbyDevice>? _found;
  final _addresses = <String, NearbyDevice>{};
  final _active = <String>{};
  List<int>? _inviteSecret;
  DateTime? _inviteUntil;
  String? _myName;
  String? _cachedId;

  Stream<SyncEngineState> get states => _state.stream;
  SyncEngineState get state => _current;

  /// Eingehende Kopplungen, die der Nutzer freigeben muss.
  Stream<PairRequest> get pairRequests => _pairRequests.stream;

  /// Abgeschlossene Kopplungen (beide Seiten).
  Stream<Peer> get pairings => _completedPairings.stream;

  void _emit(SyncEngineState next) {
    _current = next;
    if (!_state.isClosed) _state.add(next);
  }

  Future<String> get _deviceId => keys.deviceId();

  /// Startet Lauschen und Suche – nur nötig, wenn es gekoppelte Handys gibt oder gerade eingeladen wird.
  Future<void> start({bool force = false}) async {
    if (_server != null) return;
    if (!force && (await peers.all()).isEmpty) return;
    final address = bindAddress ?? InternetAddress.anyIPv4;
    ServerSocket bound;
    try {
      bound = await ServerSocket.bind(address, preferredPort);
    } on SocketException {
      bound = await ServerSocket.bind(address, 0);
    }
    final server = _server = bound..listen((socket) => unawaited(_handleIncoming(socket)));
    final me = await _deviceId;
    _found = discovery
        .start(deviceId: me, port: server.port)
        .listen((device) => unawaited(_onFound(device)), onError: (Object _) {});
    _emit(_current.copyWith(running: true));
    // Wo die Gerätesuche nicht durchkommt (manche WLANs, Emulatoren): gemerkte Adressen versuchen.
    unawaited(Future<void>.delayed(const Duration(seconds: 5), () => _server == null ? null : syncAll()));
  }

  Future<void> stop() async {
    await _found?.cancel();
    _found = null;
    await discovery.stop();
    await _server?.close();
    _server = null;
    _addresses.clear();
    _emit(const SyncEngineState());
  }

  Future<void> dispose() async {
    await stop();
    await _state.close();
    await _pairRequests.close();
    await _completedPairings.close();
  }

  // ------------------------------------------------------------------ Gerätesuche

  Future<void> _onFound(NearbyDevice device) async {
    var peer = await peers.byId(device.deviceId);
    if (peer == null) return;
    _addresses[device.deviceId] = device;
    peer = peer.copyWith(hosts: device.hosts, port: device.port);
    await peers.put(peer);
    _emit(_current.copyWith(nearby: {..._current.nearby, device.deviceId}));
    final me = await _deviceId;
    // Das Gerät mit der kleineren ID ruft an; das andere springt ein, falls es nicht klappt.
    if (me.compareTo(device.deviceId) > 0) await Future<void>.delayed(const Duration(seconds: 3));
    await syncWith(peer);
  }

  /// Gleicht mit allen gekoppelten Handys ab, die gerade sichtbar sind oder eine gemerkte Adresse haben.
  Future<void> syncAll() async {
    for (final peer in await peers.all()) {
      await syncWith(peer);
    }
  }

  /// Gleicht mit [peer] ab, falls es erreichbar ist und kein Abgleich läuft.
  Future<SyncResult?> syncWith(Peer peer) async {
    final address =
        _addresses[peer.id] ??
        (peer.hosts.isEmpty || peer.port == null
            ? null
            : NearbyDevice(deviceId: peer.id, hosts: peer.hosts, port: peer.port!));
    if (address == null || _active.contains(peer.id)) return null;
    _begin(peer.id);
    try {
      final link = await _connectAny(address.hosts, address.port);
      final channel = await SecureChannel.syncAsInitiator(
        link,
        keys: await keys.syncStaticKey(),
        deviceId: await _deviceId,
        remoteStatic: peer.publicKey,
      );
      return await _runSession(channel, peer, initiator: true);
    } on SchemaMismatchException {
      _emit(_current.copyWith(problem: 'update'));
      return null;
    } on Object {
      // Nicht erreichbar (oder abgebrochen) – gilt bis zum nächsten Fund als nicht in der Nähe.
      _emit(_current.copyWith(nearby: {..._current.nearby}..remove(peer.id)));
      return null;
    } finally {
      _end(peer.id);
    }
  }

  Future<SyncResult> _runSession(SecureChannel channel, Peer peer, {required bool initiator}) async {
    try {
      final result = await SyncSession(daos: daos, files: files).run(channel, peerId: peer.id, initiator: initiator);
      final current = await peers.byId(peer.id);
      if (current != null) await peers.put(current.copyWith(lastSyncAt: _now()));
      _emit(_current.copyWith(nearby: {..._current.nearby, peer.id}));
      return result;
    } finally {
      await channel.close();
    }
  }

  void _begin(String id) {
    _active.add(id);
    _emit(_current.copyWith(syncing: {..._current.syncing, id}));
  }

  void _end(String id) {
    _active.remove(id);
    _emit(_current.copyWith(syncing: {..._current.syncing}..remove(id)));
  }

  Future<ByteLink> _connectAny(List<String> hosts, int port) async {
    for (final host in hosts) {
      try {
        return await _connect(host, port);
      } on Object {
        // Nächste Adresse versuchen.
      }
    }
    throw SocketException('Keine Adresse erreichbar: ${hosts.join(', ')}');
  }

  // ------------------------------------------------------------------ eingehend

  Future<void> _handleIncoming(Socket socket) async {
    if (!isLocalAddress(socket.remoteAddress)) {
      socket.destroy();
      return;
    }
    final IncomingChannel incoming;
    try {
      incoming = await SecureChannel.accept(
        SocketLink(socket),
        remoteHost: socket.remoteAddress.address,
        keys: await keys.syncStaticKey(),
        pskFor: () => _inviteSecret != null && _now().isBefore(_inviteUntil!) ? _inviteSecret : null,
        peerKey: (id) async => (await peers.byId(id))?.publicKey,
        pairHello: () => {'id': _cachedId, 'name': _myName ?? 'Handy'},
      );
    } on Object {
      return;
    }
    if (incoming.kind == ChannelKind.pair) {
      await _acceptPairing(incoming);
      return;
    }
    final peer = await peers.byId(incoming.deviceId!);
    if (peer == null || _active.contains(peer.id)) {
      await incoming.channel.close();
      return;
    }
    _begin(peer.id);
    try {
      await _runSession(incoming.channel, peer, initiator: false);
    } on SchemaMismatchException {
      _emit(_current.copyWith(problem: 'update'));
    } on Object {
      // Abgebrochen (z. B. Netz weg) – beim nächsten Mal wieder.
    } finally {
      _end(peer.id);
    }
  }

  // ------------------------------------------------------------------ Koppeln: QR zeigen

  /// Neue Einladung – 5 Minuten gültig, nur einmal. `invite.encode()` kommt in den QR-Code.
  Future<PairingInvite> invite(String myName) async {
    _myName = myName;
    _cachedId = await _deviceId;
    await start(force: true);
    final addresses = bindAddress != null ? [bindAddress!.address] : await localIPv4Addresses();
    if (addresses.isEmpty) throw const SocketException('Kein lokales Netz');
    _inviteSecret = PairingInvite.newSecret();
    _inviteUntil = _now().add(inviteValidity);
    return PairingInvite(
      secret: _inviteSecret!,
      fingerprint: await fingerprint((await keys.syncStaticKey()).public),
      addresses: [for (final a in addresses) PeerAddress(a, _server!.port)],
    );
  }

  void cancelInvite() {
    _inviteSecret = null;
    _inviteUntil = null;
  }

  Future<void> _acceptPairing(IncomingChannel incoming) async {
    final id = incoming.hello['id'];
    final name = incoming.hello['name'];
    final channel = incoming.channel;
    if (id is! String || name is! String || !RegExp(r'^[0-9a-f]{12}$').hasMatch(id)) {
      await channel.close();
      return;
    }
    // Einmalig: Ein zweites Scannen derselben Einladung kommt nicht mehr durch.
    cancelInvite();
    final decision = Completer<bool>();
    _pairRequests.add(PairRequest._(name.length > 60 ? name.substring(0, 60) : name, decision));
    final ok = await decision.future.timeout(const Duration(minutes: 3), onTimeout: () => false);
    if (!ok) {
      await channel.send({'type': 'error', 'message': 'rejected'}).catchError((_) {});
      await channel.close();
      return;
    }
    final port = incoming.hello['port'];
    final peer = Peer(
      id: id,
      name: name,
      publicKey: channel.remoteStatic,
      hosts: [?incoming.remoteHost],
      port: port is int ? port : null,
    );
    await peers.put(peer);
    _completedPairings.add(peer);
    await channel.send({'type': 'pair_ok'});
    _begin(peer.id);
    try {
      await _runSession(channel, peer, initiator: false);
    } on Object {
      // Erster Abgleich unterbrochen – beim nächsten Mal.
    } finally {
      _end(peer.id);
    }
  }

  // ------------------------------------------------------------------ Koppeln: QR scannen

  /// Verbindet sich mit dem zeigenden Handy, prüft dessen Schlüssel gegen den QR-Code und wartet auf die Freigabe.
  /// Danach folgt sofort der erste Abgleich. Wirft [PairingMismatchException] oder [PairingRejectedException].
  Future<Peer> join(String qrText, String myName) async {
    final invite = PairingInvite.parse(qrText);
    final me = await _deviceId;
    await start(force: true);
    final link = await _connectAny([for (final a in invite.addresses) a.host], invite.addresses.first.port);
    final (channel, theirs) = await SecureChannel.pairAsInitiator(
      link,
      keys: await keys.syncStaticKey(),
      psk: invite.secret,
      verify: (remote) async => sameBytes(await fingerprint(remote), invite.fingerprint),
      hello: {'id': me, 'name': myName, 'port': ?_server?.port},
    );
    final id = theirs['id'];
    final name = theirs['name'];
    if (id is! String || name is! String || !RegExp(r'^[0-9a-f]{12}$').hasMatch(id)) {
      await channel.close();
      throw const PairingMismatchException();
    }
    try {
      await channel.expect('pair_ok', timeout: const Duration(minutes: 3));
    } on SyncProtocolException {
      await channel.close();
      throw const PairingRejectedException();
    }
    final peer = Peer(
      id: id,
      name: name,
      publicKey: channel.remoteStatic,
      hosts: [for (final a in invite.addresses) a.host],
      port: invite.addresses.first.port,
    );
    await peers.put(peer);
    _completedPairings.add(peer);
    _addresses[id] = NearbyDevice(
      deviceId: id,
      hosts: [for (final a in invite.addresses) a.host],
      port: invite.addresses.first.port,
    );
    _begin(id);
    try {
      await _runSession(channel, peer, initiator: true);
    } finally {
      _end(id);
    }
    return peer;
  }

  // ------------------------------------------------------------------ verwalten

  static const _deviceNameKey = 'sync_device_name';

  /// Name dieses Handys für die Kopplung (gerätelokal, nicht synchronisiert).
  Future<String?> deviceName() => daos.settings.read(_deviceNameKey);

  Future<void> setDeviceName(String name) => daos.settings.write(_deviceNameKey, name);

  /// Handy entfernen: Sein Schlüssel kommt nicht mehr durch; was es schon hat, bleibt bei ihm.
  Future<void> removePeer(String id) async {
    await peers.remove(id);
    await daos.settings.remove(SyncSession.receivedKey(id));
    _addresses.remove(id);
    _emit(_current.copyWith(nearby: {..._current.nearby}..remove(id)));
    if ((await peers.all()).isEmpty) await stop();
  }

  /// Sync beenden: alle Partner und den eigenen Schlüssel vergessen. Die Daten bleiben.
  Future<void> leave() async {
    await stop();
    for (final peer in await peers.all()) {
      await daos.settings.remove(SyncSession.receivedKey(peer.id));
    }
    await keys.deleteSyncKeys();
  }
}

/// Das andere Handy hat die Kopplung abgelehnt (oder nicht rechtzeitig bestätigt).
class PairingRejectedException implements Exception {
  const new();
}
