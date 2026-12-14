import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/sync/noise.dart';
import 'package:uheft/core/sync/transport/secure_channel.dart';

/// Eine Seite einer Leitung im Speicher.
class _PipeEnd implements ByteLink {
  new(this._out, this.input);

  final StreamController<Uint8List> _out;

  @override
  final Stream<Uint8List> input;

  @override
  void add(List<int> bytes) => _out.add(Uint8List.fromList(bytes));

  @override
  Future<void> close() async {
    if (!_out.isClosed) await _out.close();
  }
}

(_PipeEnd, _PipeEnd) _pipe() {
  final ab = StreamController<Uint8List>();
  final ba = StreamController<Uint8List>();
  return (_PipeEnd(ab, ba.stream), _PipeEnd(ba, ab.stream));
}

/// Liest Rahmen (4 Byte Länge + Inhalt) wie die Gegenseite.
class _Frames {
  new(Stream<Uint8List> input) {
    input.listen((chunk) {
      _buffer.addAll(chunk);
      while (_buffer.length >= 4) {
        final length = ByteData.sublistView(Uint8List.fromList(_buffer.sublist(0, 4))).getUint32(0);
        if (_buffer.length < 4 + length) break;
        _frames.add(Uint8List.fromList(_buffer.sublist(4, 4 + length)));
        _buffer.removeRange(0, 4 + length);
      }
    });
  }

  final _buffer = <int>[];
  final _frames = StreamController<Uint8List>();
  late final _queue = StreamIterator(_frames.stream);

  Future<Uint8List> next() async {
    if (!await _queue.moveNext().timeout(const Duration(seconds: 5))) throw StateError('Leitung zu');
    return _queue.current;
  }
}

void _writeFrame(ByteLink link, List<int> data) {
  final header = ByteData(4)..setUint32(0, data.length);
  link
    ..add(header.buffer.asUint8List())
    ..add(data);
}

void main() {
  final psk = List<int>.generate(32, (i) => i);

  test('Koppeln: beide Seiten bekommen das Hallo der anderen', () async {
    final (a, b) = _pipe();
    final keysA = await NoiseHandshakeKeys.generate();
    final keysB = await NoiseHandshakeKeys.generate();

    final incoming = SecureChannel.accept(
      a,
      keys: keysA,
      pskFor: () => psk,
      peerKey: (_) async => null,
      pairHello: () => {'id': 'aaaaaaaaaaaa', 'name': 'Handy A'},
    );
    final (channel, theirs) = await SecureChannel.pairAsInitiator(
      b,
      keys: keysB,
      psk: psk,
      verify: (remote) async => true,
      hello: {'id': 'bbbbbbbbbbbb', 'name': 'Handy B'},
    );

    expect(theirs, {'id': 'aaaaaaaaaaaa', 'name': 'Handy A'});
    expect((await incoming).hello, {'id': 'bbbbbbbbbbbb', 'name': 'Handy B'});
    await channel.send({'ok': true});
    expect(await (await incoming).channel.receive(), {'ok': true});
  });

  test('Ohne Geheimnis der Einladung erfährt ein Gerät im WLAN weder Namen noch Geräte-ID', () async {
    final (a, attacker) = _pipe();
    final keysA = await NoiseHandshakeKeys.generate();

    final incoming = SecureChannel.accept(
      a,
      keys: keysA,
      pskFor: () => psk,
      peerKey: (_) async => null,
      pairHello: () => {'id': 'aaaaaaaaaaaa', 'name': 'Handy von Mia'},
    );
    unawaited(incoming.then((_) {}, onError: (_) {}));

    final frames = _Frames(attacker.input);
    _writeFrame(attacker, utf8.encode(jsonEncode({'v': 1, 'kind': 'pair'})));
    final hs = NoiseHandshake.xxpsk3(
      initiator: true,
      staticPrivate: (await NoiseHandshakeKeys.generate()).private,
      psk: List<int>.filled(32, 0),
      prologue: utf8.encode('uheft-sync/1/pair/'),
    );
    _writeFrame(attacker, await hs.writeMessage());

    final payload = await hs.readMessage(await frames.next());

    expect(payload, isEmpty);
    _writeFrame(attacker, await hs.writeMessage(utf8.encode('{}')));
    await expectLater(incoming, throwsA(anything));
  });
}
