import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/sync/transport/secure_channel.dart';

void main() {
  // Die Gegenseite legt sofort auf (z. B. weil sie schon mit uns abgleicht). Schreiben endet dann in „Broken pipe“ –
  // das darf weder unbehandelt bleiben noch `close` hängen lassen.
  test('Schreibfehler nach Auflegen der Gegenseite: add wirft, close kommt zurück, Lesen bricht ab', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((s) => s.destroy());
    final link = await SocketLink.connect('127.0.0.1', server.port);
    final readEnd = Completer<void>();
    link.input.listen((_) {}, onError: (Object _) {}, onDone: readEnd.complete);

    final chunk = Uint8List(64 * 1024);
    Object? error;
    for (var i = 0; i < 200 && error == null; i++) {
      try {
        link.add(chunk);
      } on Object catch (e) {
        error = e;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    expect(error, isA<SocketException>());

    await link.close();
    await readEnd.future;
    await server.close();
  });
}
