import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/sync/noise.dart';

List<int> _hex(String s) => [for (var i = 0; i < s.length; i += 2) int.parse(s.substring(i, i + 2), radix: 16)];

String _toHex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

void main() {
  final vectors = ((jsonDecode(File('test/fixtures/noise_vectors.json').readAsStringSync()) as Map)['vectors'] as List)
      .cast<Map<String, dynamic>>();

  for (final v in vectors) {
    test('Testvektor ${v['protocol_name']}', () async {
      final kk = (v['protocol_name'] as String).contains('_KK_');
      NoiseHandshake make({required bool initiator}) {
        final p = initiator ? 'init' : 'resp';
        return kk
            ? NoiseHandshake.kk(
                initiator: initiator,
                staticPrivate: _hex(v['${p}_static'] as String),
                remoteStatic: _hex(v['${p}_remote_static'] as String),
                prologue: _hex(v['${p}_prologue'] as String),
                ephemeralPrivate: _hex(v['${p}_ephemeral'] as String),
              )
            : NoiseHandshake.xxpsk3(
                initiator: initiator,
                staticPrivate: _hex(v['${p}_static'] as String),
                psk: _hex((v['${p}_psks'] as List).single as String),
                prologue: _hex(v['${p}_prologue'] as String),
                ephemeralPrivate: _hex(v['${p}_ephemeral'] as String),
              );
      }

      final init = make(initiator: true);
      final resp = make(initiator: false);
      NoiseTransport? initT;
      NoiseTransport? respT;
      final messages = (v['messages'] as List).cast<Map<String, dynamic>>();
      for (var i = 0; i < messages.length; i++) {
        final payload = _hex(messages[i]['payload'] as String);
        final fromInit = i.isEven;
        final (sender, receiver) = fromInit ? (init, resp) : (resp, init);
        List<int> cipher;
        List<int> back;
        if (!sender.finished) {
          cipher = await sender.writeMessage(payload);
          back = await receiver.readMessage(cipher);
          if (init.finished && resp.finished) {
            initT = await init.split();
            respT = await resp.split();
            expect(_toHex(init.handshakeHash), v['handshake_hash']);
            expect(_toHex(resp.handshakeHash), v['handshake_hash']);
          }
        } else {
          final (s, r) = fromInit ? (initT!, respT!) : (respT!, initT!);
          cipher = await s.send.encrypt(payload);
          back = await r.receive.decrypt(cipher);
        }
        expect(_toHex(cipher), messages[i]['ciphertext'], reason: 'Nachricht $i');
        expect(back, payload);
      }
    });
  }

  Future<List<int>> key() async => (await NoiseHandshakeKeys.generate()).private;

  test('XXpsk3: falsches PSK scheitert, richtiges liefert die statischen Schlüssel', () async {
    final a = await NoiseHandshakeKeys.generate();
    final b = await NoiseHandshakeKeys.generate();
    final psk = List.filled(32, 7);
    Future<void> run(List<int> pskB) async {
      final i = NoiseHandshake.xxpsk3(initiator: true, staticPrivate: a.private, psk: psk);
      final r = NoiseHandshake.xxpsk3(initiator: false, staticPrivate: b.private, psk: pskB);
      await r.readMessage(await i.writeMessage());
      await i.readMessage(await r.writeMessage());
      await r.readMessage(await i.writeMessage());
      expect(i.remoteStatic, b.public);
      expect(r.remoteStatic, a.public);
    }

    await run(psk);
    await expectLater(run(List.filled(32, 8)), throwsA(anything));
  });

  test('KK: unbekannter Schlüssel scheitert an der ersten Nachricht', () async {
    final a = await NoiseHandshakeKeys.generate();
    final b = await NoiseHandshakeKeys.generate();
    final mallory = await key();
    final i = NoiseHandshake.kk(initiator: true, staticPrivate: mallory, remoteStatic: b.public);
    final r = NoiseHandshake.kk(initiator: false, staticPrivate: b.private, remoteStatic: a.public);
    await expectLater(r.readMessage(await i.writeMessage()), throwsA(anything));
  });
}
