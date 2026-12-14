import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/core/sync/sync_crypto.dart';
import 'package:uheft/core/sync/transport/secure_channel.dart' show PairingMismatchException;
import 'package:uheft/features/sync/application/sync_engine.dart';
import 'package:uheft/features/sync/data/peer_discovery.dart';
import 'package:uheft/features/sync/data/peers_repository.dart';

import '../../helpers/memory_secure_storage.dart';

/// Gerätesuche im Speicher: Jedes gestartete Handy sieht alle anderen.
class _FakeNetwork {
  final _devices = <String, (int, StreamController<NearbyDevice>)>{};

  PeerDiscovery get newDiscovery => _FakeDiscovery(this);

  void _announce(String id) {
    final (port, _) = _devices[id]!;
    for (final MapEntry(key: other, value: (otherPort, controller)) in _devices.entries) {
      if (other == id) continue;
      controller.add(NearbyDevice(deviceId: id, hosts: const ['127.0.0.1'], port: port));
      _devices[id]!.$2.add(NearbyDevice(deviceId: other, hosts: const ['127.0.0.1'], port: otherPort));
    }
  }
}

class _FakeDiscovery implements PeerDiscovery {
  new(this.network);

  final _FakeNetwork network;
  String? _id;

  @override
  Stream<NearbyDevice> start({required String deviceId, required int port}) {
    _id = deviceId;
    final controller = StreamController<NearbyDevice>.broadcast();
    network._devices[deviceId] = (port, controller);
    scheduleMicrotask(() => network._announce(deviceId));
    return controller.stream;
  }

  @override
  Future<void> stop() async {
    final entry = network._devices.remove(_id);
    await entry?.$2.close();
  }
}

/// Gerätesuche, die nichts findet (WLAN blockiert Bonjour, Emulator hinter NAT).
class _SilentDiscovery implements PeerDiscovery {
  @override
  Stream<NearbyDevice> start({required String deviceId, required int port}) => const Stream.empty();

  @override
  Future<void> stop() async {}
}

class _Phone {
  new _(this.db, this.daos, this.keys, this.files, this.engine);

  static Future<_Phone> create(String name, Directory root, _FakeNetwork network, {PeerDiscovery? discovery}) async {
    final keys = KeyStore(MemorySecureStorage());
    final db = AppDatabase.memory();
    final daos = Daos(db, Hlc(await keys.deviceId()));
    final files = FileCrypto(
      Uint8List.fromList(List.filled(32, name.codeUnitAt(0))),
      Directory('${root.path}/$name')..createSync(),
    );
    final engine = SyncEngine(
      daos: daos,
      files: files,
      keys: keys,
      peers: PeersRepository(keys),
      discovery: discovery ?? network.newDiscovery,
      bindAddress: InternetAddress.loopbackIPv4,
      preferredPort: 0,
    );
    return _Phone._(db, daos, keys, files, engine);
  }

  final AppDatabase db;
  final Daos daos;
  final KeyStore keys;
  final FileCrypto files;
  final SyncEngine engine;

  Future<String> get id => keys.deviceId();
}

void main() {
  late Directory root;
  late _FakeNetwork network;
  late _Phone a;
  late _Phone b;

  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() async {
    root = Directory.systemTemp.createTempSync('uheft_p2p');
    network = _FakeNetwork();
    a = await _Phone.create('a', root, network);
    b = await _Phone.create('b', root, network);
  });

  tearDown(() async {
    await a.engine.dispose();
    await b.engine.dispose();
    await a.db.close();
    await b.db.close();
    root.deleteSync(recursive: true);
  });

  /// A zeigt den QR-Code, B scannt, A gibt frei – inklusive erstem Abgleich.
  Future<Peer> pair({bool accept = true}) async {
    final qr = await a.engine.invite('iPhone Mama');
    final sub = a.engine.pairRequests.listen((r) {
      expect(r.name, 'Pixel Papa');
      accept ? r.accept() : r.reject();
    });
    try {
      return await b.engine.join(qr.encode(), 'Pixel Papa');
    } finally {
      await sub.cancel();
    }
  }

  Future<void> waitFor(Future<bool> Function() condition) async {
    for (var i = 0; i < 100; i++) {
      if (await condition()) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    fail('Zeitüberschreitung');
  }

  test('koppeln: beide Seiten haben danach die Daten des anderen, inklusive Scan', () async {
    final child = await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    final scan = Uint8List.fromList(utf8.encode('Bild der U2-Seite'));
    final stored = await a.files.store(scan, 'seite.uhf');
    await a.daos.attachments.add(childId: child.id, fileName: stored.fileName, sha256: stored.sha256);
    final note = await b.daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2025));

    final peer = await pair();

    expect(peer.name, 'iPhone Mama');
    expect((await b.daos.children.byId(child.id))?.firstName, 'Mia');
    expect(await b.files.load('seite.uhf'), scan);
    await waitFor(() async => await a.daos.children.byId(note.id) != null);
    expect((await PeersRepository(a.keys).all()).single.name, 'Pixel Papa');
  });

  test('abgelehnte Kopplung: nichts gespeichert, nichts übertragen', () async {
    await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    await expectLater(pair(accept: false), throwsA(isA<PairingRejectedException>()));
    expect(await b.db.select(b.db.children).get(), isEmpty);
    expect(await PeersRepository(b.keys).all(), isEmpty);
  });

  test('gefälschter QR-Code: falscher Fingerabdruck oder falsches Geheimnis', () async {
    final qr = await a.engine.invite('iPhone Mama');
    final wrongFingerprint = PairingInvite(secret: qr.secret, fingerprint: List.filled(16, 0), addresses: qr.addresses);
    await expectLater(b.engine.join(wrongFingerprint.encode(), 'Pixel'), throwsA(isA<PairingMismatchException>()));

    final qr2 = await a.engine.invite('iPhone Mama');
    final wrongSecret = PairingInvite(
      secret: PairingInvite.newSecret(),
      fingerprint: qr2.fingerprint,
      addresses: qr2.addresses,
    );
    await expectLater(b.engine.join(wrongSecret.encode(), 'Pixel'), throwsA(anything));
    expect(await PeersRepository(a.keys).all(), isEmpty);
  });

  test('danach automatisch: gleichzeitige Änderungen beider Eltern landen überall', () async {
    final child = await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    await pair();
    await a.engine.stop();
    await b.engine.stop();

    await a.daos.children.save((await a.daos.children.byId(child.id))!.copyWith(firstName: 'Mia Sophie'));
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await b.daos.children.save((await b.daos.children.byId(child.id))!.copyWith(lastName: 'Muster'));
    await b.daos.notes.add(child.id, 'Impftermin fragen');

    // Beide kommen ins selbe Netz: Die Gerätesuche löst den Abgleich aus.
    await a.engine.start();
    await b.engine.start();
    await waitFor(() async {
      final onA = (await a.daos.children.byId(child.id))!;
      final onB = (await b.daos.children.byId(child.id))!;
      return onA.lastName == 'Muster' &&
          onB.firstName == 'Mia Sophie' &&
          (await a.db.select(a.db.notes).get()).isNotEmpty;
    });
    await waitFor(() async => a.engine.state.syncing.isEmpty && b.engine.state.syncing.isEmpty);
    expect((await PeersRepository(b.keys).all()).single.lastSyncAt, isNotNull);
  });

  test('entferntes Handy kommt nicht mehr durch', () async {
    final child = await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    await pair();
    // Ein laufender Abgleich darf zu Ende gehen – entfernt wird danach.
    await waitFor(() async => a.engine.state.syncing.isEmpty && b.engine.state.syncing.isEmpty);
    await Future<void>.delayed(const Duration(seconds: 4));
    await waitFor(() async => a.engine.state.syncing.isEmpty && b.engine.state.syncing.isEmpty);
    await a.engine.removePeer(await b.id);
    await a.engine.start(force: true);

    await b.daos.notes.add(child.id, 'nach dem Entfernen');
    await b.engine.stop();
    await b.engine.start();
    await Future<void>.delayed(const Duration(seconds: 1));
    final peerA = (await PeersRepository(b.keys).all()).single;
    expect(await b.engine.syncWith(peerA), isNull);
    expect(await a.db.select(a.db.notes).get(), isEmpty);
  });

  test('nach einer Wiederherstellung (Sync-Einstellungen fehlen) kommt alles wieder', () async {
    final child = await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    await pair();
    await waitFor(() async => a.engine.state.syncing.isEmpty && b.engine.state.syncing.isEmpty);
    await a.engine.stop();
    await a.engine.start();
    await waitFor(() async => a.engine.state.syncing.isEmpty && b.engine.state.syncing.isEmpty);
    // Wiederherstellung einer leeren Sicherung auf B: Daten und gerätelokale Sync-Einstellungen weg.
    await b.db.delete(b.db.children).go();
    await b.db.delete(b.db.outbox).go();
    await b.db.customStatement("DELETE FROM settings WHERE key LIKE 'sync_%'");

    final peerA = (await PeersRepository(b.keys).all()).single;
    await waitFor(() async {
      await b.engine.syncWith(peerA);
      return await b.daos.children.byId(child.id) != null;
    });
    expect((await b.daos.children.byId(child.id))?.firstName, 'Mia');
  });

  test('ohne Gerätesuche: Abgleich über die bei der Kopplung gemerkte Adresse', () async {
    await b.engine.dispose();
    await b.db.close();
    b = await _Phone.create('c', root, network, discovery: _SilentDiscovery());
    final child = await a.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
    await pair();
    final stored = (await PeersRepository(b.keys).all()).single;
    expect(stored.hosts, ['127.0.0.1']);
    expect(stored.port, isNotNull);

    await b.engine.stop();
    await b.daos.notes.add(child.id, 'ohne Bonjour');
    await b.engine.start();
    await waitFor(() async => (await a.db.select(a.db.notes).get()).isNotEmpty);
  });
}
