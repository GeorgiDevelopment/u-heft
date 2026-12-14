import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:uheft/core/db/database.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('uheft_snapshot'));
  tearDown(() => dir.deleteSync(recursive: true));

  bool plaintext(File f) => String.fromCharCodes(f.readAsBytesSync().sublist(0, 16)).startsWith('SQLite format 3');

  test('Snapshot ist verschlüsselt, mit demselben Schlüssel lesbar und enthält die Daten', () async {
    final db = AppDatabase.openEncryptedFile(File('${dir.path}/uheft.sqlite'), 'geheim', inBackground: false);
    await db.into(db.settings).insert(SettingsCompanion.insert(key: 'k', value: 'v'));
    final copy = File('${dir.path}/kopie.sqlite');
    expect(await db.snapshotTo(copy), isEmpty);
    await db.close();

    expect(plaintext(copy), isFalse);
    expect(AppDatabase.verifyEncryptedFile(copy.path, 'geheim'), AppDatabase.currentSchemaVersion);
    expect(() => AppDatabase.verifyEncryptedFile(copy.path, 'falsch'), throwsA(isA<SqliteException>()));
    final reopened = AppDatabase.openEncryptedFile(copy, 'geheim', inBackground: false);
    expect((await reopened.select(reopened.settings).getSingle()).value, 'v');
    await reopened.close();
  });

  test('unverschlüsselte Kopie wird verschlüsselt', () {
    final file = File('${dir.path}/klartext.sqlite');
    sqlite3.open(file.path)
      ..execute('CREATE TABLE t(x)')
      ..userVersion = 2
      ..close();
    expect(plaintext(file), isTrue);
    expect(AppDatabase.verifyEncryptedFile(file.path, 'geheim'), 2);
    expect(plaintext(file), isFalse);
  });

  test('Einstellungen in einer geschlossenen Datei entfernen', () async {
    final file = File('${dir.path}/uheft.sqlite');
    final db = AppDatabase.openEncryptedFile(file, 'geheim', inBackground: false);
    for (final k in ['a', 'b', 'c']) {
      await db.into(db.settings).insert(SettingsCompanion.insert(key: k, value: '1'));
    }
    await db.close();
    AppDatabase.deleteSettingsInFile(file.path, 'geheim', ['a', 'c']);
    final reopened = AppDatabase.openEncryptedFile(file, 'geheim', inBackground: false);
    expect((await reopened.select(reopened.settings).get()).map((s) => s.key), ['b']);
    await reopened.close();
  });
}
