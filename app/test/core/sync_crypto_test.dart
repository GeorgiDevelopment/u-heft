import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/sync/sync_crypto.dart';

void main() {
  test('QR-Code hin und zurück, auch mit IPv6', () async {
    final invite = PairingInvite(
      secret: PairingInvite.newSecret(),
      fingerprint: await fingerprint([1, 2, 3]),
      addresses: const [PeerAddress('192.168.1.20', 41234), PeerAddress('fe80::1', 41234)],
    );
    final back = PairingInvite.parse(invite.encode());
    expect(back.secret, invite.secret);
    expect(back.fingerprint, invite.fingerprint);
    expect(back.addresses, invite.addresses);
  });

  test('fremde oder kaputte Codes werden abgelehnt', () {
    for (final text in ['https://example.org', 'uheft-pair:1:a:b:c', 'uheft-pair:2:AAAA:AAAA:1.2.3.4:1']) {
      expect(() => PairingInvite.parse(text), throwsFormatException);
    }
  });
}
