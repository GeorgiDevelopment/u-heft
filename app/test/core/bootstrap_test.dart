import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/security/key_store.dart';

void main() {
  late Directory dir;
  late AppPaths paths;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('uheft_bootstrap');
    paths = AppPaths(Directory('${dir.path}/support')..createSync(), Directory('${dir.path}/tmp')..createSync());
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> start() async {
    final env = await Bootstrap(paths, KeyStore(), inBackground: false).open();
    await env.dispose();
  }

  test('Neuinstallation (iOS: Schlüsselbund blieb) vergisst die Kopplung, nicht die Datenschlüssel', () async {
    await start();
    final keys = KeyStore();
    final dbKey = await keys.databaseKey();
    final syncKey = await keys.syncStaticKey();
    await keys.writeSyncPeers('[]');

    // App gelöscht: App-Verzeichnis weg, Schlüsselbund bleibt.
    dir.deleteSync(recursive: true);
    paths.support.createSync(recursive: true);
    paths.temp.createSync(recursive: true);
    await start();

    expect(await keys.syncPeers(), isNull);
    expect((await keys.syncStaticKey()).private, isNot(syncKey.private), reason: 'neuer Schlüssel beim Koppeln');
    expect(await keys.databaseKey(), dbKey, reason: 'alte Sicherungen bleiben mit dem Code lesbar');
  });

  test('normaler Start behält die Kopplung', () async {
    await start();
    final keys = KeyStore();
    await keys.writeSyncPeers('[]');
    await start();
    expect(await keys.syncPeers(), '[]');
  });
}
