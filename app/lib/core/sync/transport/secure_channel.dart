import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:uheft/core/sync/noise.dart';
import 'package:uheft/core/sync/transport/local_network.dart';

/// Größte Nachricht im Kanal (Klartext) – Scans gehen in Stücken.
const maxFrame = 1 << 20;

/// Byte-Verbindung (TCP oder in Tests eine Pipe im Speicher).
abstract interface class ByteLink {
  Stream<Uint8List> get input;
  void add(List<int> bytes);
  Future<void> close();
}

class SocketLink implements ByteLink {
  /// Schreibfehler (z. B. „Broken pipe“, wenn die Gegenseite schon geschlossen hat) meldet ein Dart-`Socket` nur über
  /// `done`. Ohne Zuhörer wären sie unbehandelt; hier merkt sich der Link den Fehler, und das nächste [add] wirft ihn.
  /// Die Lese-Seite bekommt denselben Fehler über [input], sodass ein wartendes Lesen abbricht.
  new(this.socket) {
    socket.done.then<void>(
      (_) {},
      onError: (Object e) => _writeError ??= e is SocketException ? e : SocketException('Schreiben fehlgeschlagen: $e'),
    );
  }

  final Socket socket;
  SocketException? _writeError;

  /// Wie lange [close] höchstens auf ausstehende Daten wartet.
  static const _flushLimit = Duration(seconds: 2);

  @override
  Stream<Uint8List> get input => socket;

  @override
  void add(List<int> bytes) {
    if (_writeError case final error?) throw error;
    socket.add(bytes);
  }

  @override
  Future<void> close() async {
    // Nach einem Schreibfehler wird `flush` nie fertig (der IOSink wartet auf einen Abschluss, der nicht mehr kommt) –
    // daher zusammen mit `done` abwarten, das in dem Fall mit dem Fehler endet. Die Grenze greift, wenn die Gegenseite
    // nicht mehr liest.
    if (_writeError == null) {
      await Future.any([socket.flush(), socket.done]).timeout(_flushLimit).then<void>((_) {}, onError: (Object _) {});
    }
    socket.destroy();
  }

  /// Nur Adressen im lokalen Netz.
  static Future<SocketLink> connect(String host, int port, {Duration timeout = const Duration(seconds: 4)}) async {
    if (!isLocalHost(host)) throw SocketException('Keine Adresse im lokalen Netz: $host');
    return SocketLink(await Socket.connect(host, port, timeout: timeout));
  }
}

/// Liest Rahmen `u32 Länge ‖ Inhalt` aus einem Byte-Strom.
class _FrameReader {
  new(Stream<Uint8List> input) {
    _sub = input.listen(_onData, onError: _fail, onDone: () => _fail(const SocketException('Verbindung beendet')));
  }

  late final StreamSubscription<Uint8List> _sub;
  final _buffer = BytesBuilder(copy: false);
  final _frames = Queue<Uint8List>();
  final _waiting = Queue<Completer<Uint8List>>();
  Object? _error;

  void _onData(Uint8List data) {
    _buffer.add(data);
    var bytes = _buffer.takeBytes();
    while (bytes.length >= 4) {
      final length = ByteData.sublistView(bytes).getUint32(0);
      if (length > maxFrame + 64) return _fail(const FormatException('Rahmen zu groß'));
      if (bytes.length < 4 + length) break;
      final frame = Uint8List.sublistView(bytes, 4, 4 + length);
      bytes = Uint8List.sublistView(bytes, 4 + length);
      if (_waiting.isNotEmpty) {
        _waiting.removeFirst().complete(Uint8List.fromList(frame));
      } else {
        _frames.add(Uint8List.fromList(frame));
      }
    }
    _buffer.add(bytes);
  }

  void _fail(Object error) {
    _error ??= error;
    while (_waiting.isNotEmpty) {
      _waiting.removeFirst().completeError(error);
    }
  }

  Future<Uint8List> next({Duration timeout = const Duration(seconds: 30)}) {
    if (_frames.isNotEmpty) return Future.syncValue(_frames.removeFirst());
    if (_error != null) return Future.error(_error!);
    final c = Completer<Uint8List>();
    _waiting.add(c);
    return c.future.timeout(timeout);
  }

  Future<void> cancel() => _sub.cancel();
}

/// Art der Verbindung – steht unverschlüsselt am Anfang und fließt in den Noise-Prolog ein.
enum ChannelKind { pair, sync }

/// Verschlüsselter Kanal zwischen zwei Handys (Noise). Nachrichten sind JSON-Objekte.
class SecureChannel {
  new _(this._link, this._reader, this._transport, this.remoteStatic);

  final ByteLink _link;
  final _FrameReader _reader;
  final NoiseTransport _transport;

  /// Statischer Schlüssel der Gegenseite.
  final List<int> remoteStatic;

  static const _version = 1;

  static List<int> _prologue(ChannelKind kind, String? deviceId) =>
      utf8.encode('uheft-sync/$_version/${kind.name}/${deviceId ?? ''}');

  static void _writeFrame(ByteLink link, List<int> data) {
    final header = ByteData(4)..setUint32(0, data.length);
    link
      ..add(header.buffer.asUint8List())
      ..add(data);
  }

  /// Kopf: Art und (beim Abgleich) die Geräte-ID des Anrufers, damit die Gegenseite den passenden Schlüssel kennt.
  static void _writeHeader(ByteLink link, ChannelKind kind, String? deviceId) =>
      _writeFrame(link, utf8.encode(jsonEncode({'v': _version, 'kind': kind.name, 'id': ?deviceId})));

  /// Koppeln als scannendes Handy (Initiator). [verify] prüft den statischen Schlüssel der Gegenseite, bevor das
  /// eigene Gerät sich zu erkennen gibt; [hello] geht verschlüsselt mit.
  static Future<(SecureChannel, Map<String, dynamic>)> pairAsInitiator(
    ByteLink link, {
    required NoiseHandshakeKeys keys,
    required List<int> psk,
    required Future<bool> Function(List<int> remoteStatic) verify,
    required Map<String, Object?> hello,
  }) async {
    final reader = _FrameReader(link.input);
    try {
      _writeHeader(link, ChannelKind.pair, null);
      final hs = NoiseHandshake.xxpsk3(
        initiator: true,
        staticPrivate: keys.private,
        psk: psk,
        prologue: _prologue(ChannelKind.pair, null),
      );
      _writeFrame(link, await hs.writeMessage());
      final early = await hs.readMessage(await reader.next());
      if (!await verify(hs.remoteStatic!)) throw const PairingMismatchException();
      _writeFrame(link, await hs.writeMessage(utf8.encode(jsonEncode(hello))));
      final channel = SecureChannel._(link, reader, await hs.split(), hs.remoteStatic!);
      // Die Gegenseite schickt ihr Hallo erst nach dem PSK (siehe [accept]); ältere Versionen schon in Nachricht 2.
      final theirs = early.isEmpty
          ? await channel.receive(timeout: const Duration(seconds: 30))
          : jsonDecode(utf8.decode(early)) as Map<String, dynamic>;
      return (channel, theirs);
    } on Object {
      await reader.cancel();
      await link.close();
      rethrow;
    }
  }

  /// Abgleich als anrufendes Handy.
  static Future<SecureChannel> syncAsInitiator(
    ByteLink link, {
    required NoiseHandshakeKeys keys,
    required String deviceId,
    required List<int> remoteStatic,
  }) async {
    final reader = _FrameReader(link.input);
    try {
      _writeHeader(link, ChannelKind.sync, deviceId);
      final hs = NoiseHandshake.kk(
        initiator: true,
        staticPrivate: keys.private,
        remoteStatic: remoteStatic,
        prologue: _prologue(ChannelKind.sync, deviceId),
      );
      _writeFrame(link, await hs.writeMessage());
      await hs.readMessage(await reader.next());
      return SecureChannel._(link, reader, await hs.split(), remoteStatic);
    } on Object {
      await reader.cancel();
      await link.close();
      rethrow;
    }
  }

  /// Nimmt eine Verbindung an. [pskFor] liefert das Geheimnis einer offenen Einladung (sonst `null` → ablehnen),
  /// [peerKey] den Schlüssel eines gekoppelten Geräts (sonst `null` → ablehnen).
  static Future<IncomingChannel> accept(
    ByteLink link, {
    required NoiseHandshakeKeys keys,
    required List<int>? Function() pskFor,
    required Future<List<int>?> Function(String deviceId) peerKey,
    required Map<String, Object?> Function() pairHello,
    String? remoteHost,
  }) async {
    final reader = _FrameReader(link.input);
    try {
      final header = jsonDecode(utf8.decode(await reader.next(timeout: const Duration(seconds: 5))));
      if (header is! Map || header['v'] != _version) throw const FormatException('Unbekannte Protokollversion');
      if (header['kind'] == ChannelKind.pair.name) {
        final psk = pskFor();
        if (psk == null) throw const FormatException('Keine offene Einladung');
        final hs = NoiseHandshake.xxpsk3(
          initiator: false,
          staticPrivate: keys.private,
          psk: psk,
          prologue: _prologue(ChannelKind.pair, null),
        );
        await hs.readMessage(await reader.next());
        // Nachricht 2 ohne Inhalt: Erst Nachricht 3 beweist, dass die Gegenseite das Geheimnis der Einladung kennt.
        // Vorher könnte jedes Gerät im WLAN Nachricht 2 lesen – Geräte-ID und Name gehen deshalb erst danach raus.
        _writeFrame(link, await hs.writeMessage());
        final theirs = jsonDecode(utf8.decode(await hs.readMessage(await reader.next()))) as Map<String, dynamic>;
        final channel = SecureChannel._(link, reader, await hs.split(), hs.remoteStatic!);
        await channel.send(pairHello());
        return IncomingChannel(ChannelKind.pair, channel, hello: theirs, remoteHost: remoteHost);
      }
      final id = header['id'];
      if (header['kind'] != ChannelKind.sync.name || id is! String) throw const FormatException('Ungültiger Kopf');
      final remote = await peerKey(id);
      if (remote == null) throw const FormatException('Unbekanntes Gerät');
      final hs = NoiseHandshake.kk(
        initiator: false,
        staticPrivate: keys.private,
        remoteStatic: remote,
        prologue: _prologue(ChannelKind.sync, id),
      );
      await hs.readMessage(await reader.next());
      _writeFrame(link, await hs.writeMessage());
      return IncomingChannel(ChannelKind.sync, SecureChannel._(link, reader, await hs.split(), remote), deviceId: id);
    } on Object {
      await reader.cancel();
      await link.close();
      rethrow;
    }
  }

  Future<void> send(Map<String, Object?> message) async {
    final plain = utf8.encode(jsonEncode(message));
    if (plain.length > maxFrame) throw ArgumentError('Nachricht zu groß');
    _writeFrame(_link, await _transport.send.encrypt(plain));
  }

  Future<Map<String, dynamic>> receive({Duration timeout = const Duration(seconds: 60)}) async {
    final plain = await _transport.receive.decrypt(await _reader.next(timeout: timeout));
    return jsonDecode(utf8.decode(plain)) as Map<String, dynamic>;
  }

  /// Wartet auf eine Nachricht der Art [type]; eine `error`-Nachricht der Gegenseite bricht ab.
  Future<Map<String, dynamic>> expect(String type, {Duration timeout = const Duration(seconds: 60)}) async {
    final message = await receive(timeout: timeout);
    if (message['type'] == 'error') throw SyncProtocolException(message['message'] as String? ?? 'Abbruch');
    if (message['type'] != type) throw SyncProtocolException('Erwartet $type, bekommen ${message['type']}');
    return message;
  }

  Future<void> close() async {
    await _reader.cancel();
    await _link.close();
  }
}

class IncomingChannel {
  new(this.kind, this.channel, {this.hello = const {}, this.deviceId, this.remoteHost});

  final ChannelKind kind;
  final SecureChannel channel;

  /// Beim Koppeln: was das neue Gerät über sich schickt.
  final Map<String, dynamic> hello;

  /// Beim Abgleich: das anrufende Gerät.
  final String? deviceId;

  /// Adresse, von der die Verbindung kam.
  final String? remoteHost;
}

/// Der Schlüssel des zeigenden Handys passt nicht zum QR-Code.
class PairingMismatchException implements Exception {
  const new();
}

class SyncProtocolException implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'SyncProtocolException: $message';
}
