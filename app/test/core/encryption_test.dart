import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/sync/hlc.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('uheft_enc'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('Datenbankdatei ist verschlüsselt und nur mit dem Schlüssel lesbar', () async {
    final file = File('${dir.path}/test.sqlite');
    final db = AppDatabase.openEncryptedFile(file, 'richtig', inBackground: false);
    await Daos(db, Hlc('t')).children.create(firstName: 'Geheimname', birthDate: DateTime.utc(2026));
    await db.close();

    final bytes = file.readAsBytesSync();
    expect(String.fromCharCodes(bytes).contains('SQLite format 3'), isFalse);
    expect(String.fromCharCodes(bytes).contains('Geheimname'), isFalse);

    final wrong = AppDatabase.openEncryptedFile(file, 'falsch', inBackground: false);
    await expectLater(wrong.select(wrong.children).get(), throwsA(anything));
    await wrong.close();

    final again = AppDatabase.openEncryptedFile(file, 'richtig', inBackground: false);
    expect((await again.select(again.children).get()).single.firstName, 'Geheimname');
    await again.close();
  });
}
