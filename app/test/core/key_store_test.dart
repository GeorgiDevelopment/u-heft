import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/security/key_store.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('Datenschlüssel austauschen lässt die Geräte-ID unberührt', () async {
    final keys = KeyStore();
    final device = await keys.deviceId();
    final before = await keys.dataKeys();
    final other = DataKeys(before.files, before.db);
    await keys.writeDataKeys(other);
    expect((await keys.dataKeys()).db, other.db);
    expect(await keys.deviceId(), device);
  });

  test('beiseitelegen und zurückrollen – inklusive Wiederherstellungscode', () async {
    final keys = KeyStore();
    final original = await keys.dataKeys();
    final code = RecoveryCode.generate(Random(1));
    await keys.writeRecoveryCode(code);

    await keys.stashPreviousDataKeys();
    await keys.writeDataKeys(DataKeys(original.files, original.db));
    await keys.writeRecoveryCode(RecoveryCode.generate(Random(2)));
    await keys.restorePreviousDataKeys();

    expect((await keys.dataKeys()).db, original.db);
    expect(await keys.recoveryCode(), code);
    // Zweites Zurückrollen ohne beiseitegelegte Schlüssel ändert nichts.
    await keys.restorePreviousDataKeys();
    expect((await keys.dataKeys()).db, original.db);
  });

  test('DataKeys.fromJson prüft Inhalt und Länge', () {
    expect(() => DataKeys.fromJson({'db': 'AA==', 'files': 'AA=='}), throwsFormatException);
    expect(() => DataKeys.fromJson({'db': 1}), throwsFormatException);
  });
}
