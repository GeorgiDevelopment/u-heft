import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

/// Noise-Protokoll (Revision 34, noiseprotocol.org) mit 25519, ChaChaPoly und SHA256 – genau die zwei Muster des
/// Familien-Syncs:
///
/// - **XXpsk3** zum Koppeln: Beide kennen sich noch nicht; das PSK ist das Geheimnis aus dem QR-Code. Wer es nicht
///   kennt, kann sich weder einklinken noch dazwischenschalten. Beide erfahren den statischen Schlüssel des anderen.
/// - **KK** zum Abgleichen: Beide kennen den statischen Schlüssel des anderen aus der Kopplung. Fremde Geräte scheitern
///   an der ersten Nachricht; ephemere Schlüssel geben Forward Secrecy.
///
/// Geprüft gegen die Testvektoren von cacophony (`test/fixtures/noise_vectors.json`).
class NoiseHandshake {
  new _(
    this._protocol,
    this._pattern,
    this._s,
    this._rs,
    this._psk,
    this._prologue,
    this._fixedEphemeral, {
    required this.initiator,
  });

  /// Abgleich zweier gekoppelter Geräte.
  factory kk({
    required bool initiator,
    required List<int> staticPrivate,
    required List<int> remoteStatic,
    List<int> prologue = const [],
    List<int>? ephemeralPrivate,
  }) => NoiseHandshake._(
    'Noise_KK_25519_ChaChaPoly_SHA256',
    _kk,
    staticPrivate,
    remoteStatic,
    null,
    prologue,
    ephemeralPrivate,
    initiator: initiator,
  );

  /// Kopplung mit dem Geheimnis aus dem QR-Code als PSK (32 Byte).
  factory xxpsk3({
    required bool initiator,
    required List<int> staticPrivate,
    required List<int> psk,
    List<int> prologue = const [],
    List<int>? ephemeralPrivate,
  }) {
    if (psk.length != 32) throw ArgumentError('PSK muss 32 Byte lang sein');
    return NoiseHandshake._(
      'Noise_XXpsk3_25519_ChaChaPoly_SHA256',
      _xxpsk3,
      staticPrivate,
      null,
      psk,
      prologue,
      ephemeralPrivate,
      initiator: initiator,
    );
  }

  static const _kk = _Pattern(
    preInitiator: true,
    preResponder: true,
    messages: [
      ['e', 'es', 'ss'],
      ['e', 'ee', 'se'],
    ],
  );
  static const _xxpsk3 = _Pattern(
    messages: [
      ['e'],
      ['e', 'ee', 's', 'es'],
      ['s', 'se', 'psk'],
    ],
  );

  final bool initiator;
  final String _protocol;
  final _Pattern _pattern;
  final List<int> _prologue;
  final List<int> _s;
  final List<int>? _psk;
  final List<int>? _fixedEphemeral;
  List<int>? _rs;
  late List<int> _sPub;
  late List<int> _e;
  late List<int> _ePub;
  late List<int> _re;
  _SymmetricState? _sym;
  int _index = 0;

  bool get finished => _index >= _pattern.messages.length;

  /// Ist als Nächstes eine eigene Nachricht dran?
  bool get myTurn => !finished && (_index.isEven == initiator);

  /// Statischer Schlüssel der Gegenseite (bei KK von Anfang an, bei XXpsk3 nach ihrer `s`-Nachricht).
  List<int>? get remoteStatic => _rs;

  /// Hash über den ganzen Handshake – nach dem Ende gleich auf beiden Seiten.
  List<int> get handshakeHash => _sym!.h;

  Future<_SymmetricState> _state() async {
    if (_sym != null) return _sym!;
    final sym = await _SymmetricState.initialize(_protocol);
    _sPub = await _publicKey(_s);
    await sym.mixHash(_prologue);
    if (_pattern.preInitiator) await sym.mixHash(initiator ? _sPub : _rs!);
    if (_pattern.preResponder) await sym.mixHash(initiator ? _rs! : _sPub);
    return _sym = sym;
  }

  Future<Uint8List> writeMessage([List<int> payload = const []]) async {
    if (!myTurn) throw StateError('Nicht an der Reihe');
    final sym = await _state();
    final out = BytesBuilder();
    for (final token in _pattern.messages[_index]) {
      switch (token) {
        case 'e':
          _e = _fixedEphemeral ?? await _newPrivateKey();
          _ePub = await _publicKey(_e);
          out.add(_ePub);
          await sym.mixHash(_ePub);
          if (_psk != null) await sym.mixKey(_ePub);
        case 's':
          out.add(await sym.encryptAndHash(_sPub));
        case 'psk':
          await sym.mixKeyAndHash(_psk!);
        default:
          await sym.mixKey(await _dh(token));
      }
    }
    out.add(await sym.encryptAndHash(payload));
    _index++;
    return out.takeBytes();
  }

  /// Liest eine Nachricht der Gegenseite und liefert ihren Inhalt. Wirft bei falschem Schlüssel oder PSK.
  Future<Uint8List> readMessage(List<int> message) async {
    if (finished || myTurn) throw StateError('Nicht an der Reihe');
    final sym = await _state();
    var offset = 0;
    List<int> take(int n) {
      if (offset + n > message.length) throw const FormatException('Noise-Nachricht zu kurz');
      final part = message.sublist(offset, offset + n);
      offset += n;
      return part;
    }

    for (final token in _pattern.messages[_index]) {
      switch (token) {
        case 'e':
          _re = take(32);
          await sym.mixHash(_re);
          if (_psk != null) await sym.mixKey(_re);
        case 's':
          _rs = await sym.decryptAndHash(take(sym.hasKey ? 48 : 32));
        case 'psk':
          await sym.mixKeyAndHash(_psk!);
        default:
          await sym.mixKey(await _dh(token));
      }
    }
    final payload = await sym.decryptAndHash(message.sublist(offset));
    _index++;
    return Uint8List.fromList(payload);
  }

  /// Nach dem Handshake: getrennte Schlüssel zum Senden und Empfangen.
  Future<NoiseTransport> split() async {
    if (!finished) throw StateError('Handshake noch nicht fertig');
    final (c1, c2) = await _sym!.split();
    return initiator ? NoiseTransport._(c1, c2) : NoiseTransport._(c2, c1);
  }

  Future<List<int>> _dh(String token) {
    // es/se: Der erste Buchstabe gehört zum Initiator, der zweite zum Responder.
    final mine = switch (token) {
      'ee' => (_e, _re),
      'ss' => (_s, _rs!),
      'es' => initiator ? (_e, _rs!) : (_s, _re),
      'se' => initiator ? (_s, _re) : (_e, _rs!),
      _ => throw StateError('Unbekanntes Token $token'),
    };
    return x25519(mine.$1, mine.$2);
  }
}

class _Pattern {
  const new({required this.messages, this.preInitiator = false, this.preResponder = false});

  final bool preInitiator;
  final bool preResponder;
  final List<List<String>> messages;
}

final _x = X25519();
final _aead = Chacha20.poly1305Aead();
final _sha = Sha256();

Future<List<int>> _newPrivateKey() async => await (await _x.newKeyPair()).extractPrivateKeyBytes();

Future<List<int>> _publicKey(List<int> private) async =>
    (await (await _x.newKeyPairFromSeed(private)).extractPublicKey()).bytes;

/// X25519(private, public).
Future<List<int>> x25519(List<int> private, List<int> public) async {
  final shared = await _x.sharedSecretKey(
    keyPair: await _x.newKeyPairFromSeed(private),
    remotePublicKey: SimplePublicKey(public, type: KeyPairType.x25519),
  );
  return await shared.extractBytes();
}

Future<List<int>> _hmac(List<int> key, List<int> data) async =>
    (await Hmac.sha256().calculateMac(data, secretKey: SecretKey(key))).bytes;

/// HKDF nach Noise (Abschnitt 4.3) mit 2 oder 3 Ausgaben.
Future<List<List<int>>> _hkdf(List<int> chainingKey, List<int> ikm, int outputs) async {
  final temp = await _hmac(chainingKey, ikm);
  final o1 = await _hmac(temp, [1]);
  final o2 = await _hmac(temp, [...o1, 2]);
  if (outputs == 2) return [o1, o2];
  return [
    o1,
    o2,
    await _hmac(temp, [...o2, 3]),
  ];
}

/// CipherState: ChaChaPoly mit Zähler-Nonce (4 Null-Bytes ‖ n als u64 little-endian).
class NoiseCipher {
  new _(this._key);

  final List<int>? _key;
  int _n = 0;

  bool get hasKey => _key != null;

  List<int> _nonce() {
    final data = ByteData(12)..setUint64(4, _n, Endian.little);
    return data.buffer.asUint8List();
  }

  Future<List<int>> encrypt(List<int> plain, {List<int> ad = const []}) async {
    if (_key == null) return plain;
    final box = await _aead.encrypt(plain, secretKey: SecretKey(_key), nonce: _nonce(), aad: ad);
    _n++;
    return box.concatenation(nonce: false);
  }

  /// Wirft [SecretBoxAuthenticationError], wenn Schlüssel oder Daten nicht passen.
  Future<List<int>> decrypt(List<int> sealed, {List<int> ad = const []}) async {
    if (_key == null) return sealed;
    if (sealed.length < 16) throw const FormatException('Noise-Chiffretext zu kurz');
    final box = SecretBox(
      sealed.sublist(0, sealed.length - 16),
      nonce: _nonce(),
      mac: Mac(sealed.sublist(sealed.length - 16)),
    );
    final plain = await _aead.decrypt(box, secretKey: SecretKey(_key), aad: ad);
    _n++;
    return plain;
  }
}

class _SymmetricState {
  new _(this.h) : ck = h;

  static Future<_SymmetricState> initialize(String protocol) async {
    final name = utf8.encode(protocol);
    final h = name.length <= 32 ? [...name, ...List.filled(32 - name.length, 0)] : (await _sha.hash(name)).bytes;
    return _SymmetricState._(h);
  }

  List<int> h;
  List<int> ck;
  NoiseCipher _cipher = NoiseCipher._(null);

  bool get hasKey => _cipher.hasKey;

  Future<void> mixHash(List<int> data) async => h = (await _sha.hash([...h, ...data])).bytes;

  Future<void> mixKey(List<int> ikm) async {
    final out = await _hkdf(ck, ikm, 2);
    ck = out[0];
    _cipher = NoiseCipher._(out[1]);
  }

  Future<void> mixKeyAndHash(List<int> ikm) async {
    final out = await _hkdf(ck, ikm, 3);
    ck = out[0];
    await mixHash(out[1]);
    _cipher = NoiseCipher._(out[2]);
  }

  Future<List<int>> encryptAndHash(List<int> plain) async {
    final cipher = await _cipher.encrypt(plain, ad: h);
    await mixHash(cipher);
    return cipher;
  }

  Future<List<int>> decryptAndHash(List<int> cipher) async {
    final plain = await _cipher.decrypt(cipher, ad: h);
    await mixHash(cipher);
    return plain;
  }

  Future<(NoiseCipher, NoiseCipher)> split() async {
    final out = await _hkdf(ck, const [], 2);
    return (NoiseCipher._(out[0]), NoiseCipher._(out[1]));
  }
}

/// Verschlüsselter Kanal nach dem Handshake.
class NoiseTransport {
  new _(this.send, this.receive);

  final NoiseCipher send;
  final NoiseCipher receive;
}

/// Statisches X25519-Schlüsselpaar eines Geräts.
class NoiseHandshakeKeys {
  const new(this.private, this.public);

  static Future<NoiseHandshakeKeys> generate() async {
    final private = await _newPrivateKey();
    return NoiseHandshakeKeys(private, await _publicKey(private));
  }

  static Future<NoiseHandshakeKeys> fromPrivate(List<int> private) async =>
      NoiseHandshakeKeys(private, await _publicKey(private));

  final List<int> private;
  final List<int> public;
}
