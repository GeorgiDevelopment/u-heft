import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/backup/backup_archive.dart';
import 'package:uheft/core/backup/recovery_code.dart';

void main() {
  late Directory dir;
  final code = RecoveryCode.generate(Random(7));
  const chunk = 1024;

  setUp(() => dir = Directory.systemTemp.createTempSync('uheft_archive'));
  tearDown(() => dir.deleteSync(recursive: true));

  File source(String name, int size, [int seed = 0]) {
    final rnd = Random(seed);
    return File('${dir.path}/src/$name')
      ..createSync(recursive: true)
      ..writeAsBytesSync(Uint8List.fromList(List.generate(size, (_) => rnd.nextInt(256))));
  }

  final manifest = BackupManifest(
    createdAt: DateTime.utc(2026, 10, 5, 9),
    appVersion: '0.4.0+5',
    schemaVersion: 2,
    childNames: const ['Mia', 'Ben'],
    scanCount: 2,
  );

  Future<File> writeSample({List<BackupSource>? sources}) async {
    final out = File('${dir.path}/sicherung.uheft');
    await BackupArchive.write(
      out: out,
      code: code.bytes,
      manifest: manifest,
      chunkSize: chunk,
      sources:
          sources ??
          [
            BackupSource('db/uheft.sqlite', source('db', 2500, 1)),
            BackupSource('keys.json', source('keys', 40, 2)),
            BackupSource('scans/a.uhf', source('a', 0, 3)),
            BackupSource('scans/b.uhf', source('b', chunk, 4)),
          ],
    );
    return out;
  }

  test('Hin und zurück: Manifest, Dateien über mehrere Chunks, leere Datei', () async {
    final file = await writeSample();
    final preview = await BackupArchive.readManifest(file, code.bytes);
    expect(preview.childNames, ['Mia', 'Ben']);
    expect(preview.schemaVersion, 2);
    expect(preview.entries.map((e) => e.name), ['db/uheft.sqlite', 'keys.json', 'scans/a.uhf', 'scans/b.uhf']);

    final target = Directory('${dir.path}/out');
    final extracted = await BackupArchive.extract(file, code.bytes, target);
    expect(extracted.createdAt, DateTime.utc(2026, 10, 5, 9));
    for (final (name, src) in [
      ('db/uheft.sqlite', 'db'),
      ('keys.json', 'keys'),
      ('scans/a.uhf', 'a'),
      ('scans/b.uhf', 'b'),
    ]) {
      expect(
        File('${target.path}/$name').readAsBytesSync(),
        File('${dir.path}/src/$src').readAsBytesSync(),
        reason: name,
      );
    }
  });

  test('Datei ist vollständig verschlüsselt (kein Klartext außer Header)', () async {
    final file = await writeSample();
    final text = String.fromCharCodes(file.readAsBytesSync());
    expect(text, startsWith('UHB1'));
    expect(text, isNot(contains('Mia')));
    expect(text, isNot(contains('uheft.sqlite')));
  });

  test('falscher Code', () async {
    final file = await writeSample();
    final other = RecoveryCode.generate(Random(8));
    await expectLater(BackupArchive.readManifest(file, other.bytes), throwsA(isA<WrongRecoveryCodeException>()));
    await expectLater(
      BackupArchive.extract(file, other.bytes, Directory('${dir.path}/x')),
      throwsA(isA<WrongRecoveryCodeException>()),
    );
  });

  test('ein gekipptes Bit fällt auf', () async {
    final file = await writeSample();
    final bytes = file.readAsBytesSync();
    bytes[bytes.length - 200] ^= 0x01;
    file.writeAsBytesSync(bytes);
    await expectLater(
      BackupArchive.extract(file, code.bytes, Directory('${dir.path}/x')),
      throwsA(isA<CorruptBackupException>()),
    );
  });

  test('abgeschnittene Datei fällt auf', () async {
    final file = await writeSample();
    final bytes = file.readAsBytesSync();
    file.writeAsBytesSync(bytes.sublist(0, bytes.length - 60));
    await expectLater(
      BackupArchive.extract(file, code.bytes, Directory('${dir.path}/x')),
      throwsA(isA<CorruptBackupException>()),
    );
  });

  test('angehängte Daten fallen auf', () async {
    final file = await writeSample();
    file.writeAsBytesSync([...file.readAsBytesSync(), 1, 2, 3], flush: true);
    await expectLater(
      BackupArchive.extract(file, code.bytes, Directory('${dir.path}/x')),
      throwsA(isA<CorruptBackupException>()),
    );
  });

  test('vertauschte Chunks fallen auf', () async {
    // Zwei Dateien mit genau einem vollen Chunk – deren Rahmen sind gleich lang.
    final file = await writeSample(
      sources: [BackupSource('scans/a.uhf', source('a', chunk, 1)), BackupSource('scans/b.uhf', source('b', chunk, 2))],
    );
    final bytes = file.readAsBytesSync();
    const frame = 4 + chunk + 16;
    final trailerAndRest = bytes.length;
    // Header 32, dann Manifest (ein Chunk), dann a, dann b.
    final manifestFrame = 4 + (ByteData.sublistView(bytes, 32, 36).getUint32(0) & 0x7fffffff) + 16;
    final a = 32 + manifestFrame;
    final b = a + frame;
    expect(b + frame, lessThan(trailerAndRest));
    final swapped = Uint8List.fromList(bytes)
      ..setRange(a, a + frame, bytes.sublist(b, b + frame))
      ..setRange(b, b + frame, bytes.sublist(a, a + frame));
    file.writeAsBytesSync(swapped);
    await expectLater(
      BackupArchive.extract(file, code.bytes, Directory('${dir.path}/x')),
      throwsA(isA<CorruptBackupException>()),
    );
  });

  test('keine U-Heft-Sicherung', () async {
    final file = File('${dir.path}/fremd.uheft')..writeAsStringSync('PK irgendwas, das kein Backup ist');
    await expectLater(BackupArchive.readManifest(file, code.bytes), throwsA(isA<CorruptBackupException>()));
  });

  test('unzulässige Pfade werden schon beim Schreiben abgelehnt', () async {
    expect(() => writeSample(sources: [BackupSource('../../etc/passwd', source('x', 1))]), throwsArgumentError);
  });

  test('fehlende Dateien landen im Manifest statt die Sicherung abzubrechen', () async {
    final file = await writeSample(
      sources: [
        BackupSource('keys.json', source('keys', 40)),
        BackupSource('scans/weg.uhf', File('${dir.path}/gibt-es-nicht.uhf')),
      ],
    );
    final m = await BackupArchive.extract(file, code.bytes, Directory('${dir.path}/out'));
    expect(m.entries.map((e) => e.name), ['keys.json']);
    expect(m.missing, ['scans/weg.uhf']);
  });

  test('ohne Code: lesbar ohne Code, als ungeschützt erkennbar; mit Code bleibt der Code Pflicht', () async {
    final open = File('${dir.path}/ohne-code.uheft');
    await BackupArchive.write(
      out: open,
      code: null,
      manifest: manifest,
      chunkSize: chunk,
      sources: [BackupSource('db/uheft.sqlite', source('db', 2500, 1))],
    );
    expect(await BackupArchive.isProtected(open), isFalse);
    expect((await BackupArchive.readManifest(open, null)).childNames, ['Mia', 'Ben']);
    // Ein trotzdem eingegebener Code stört nicht.
    expect((await BackupArchive.readManifest(open, code.bytes)).childNames, ['Mia', 'Ben']);
    final out = Directory('${dir.path}/out-open');
    await BackupArchive.extract(open, null, out);
    expect(File('${out.path}/db/uheft.sqlite').readAsBytesSync(), source('db', 2500, 1).readAsBytesSync());

    final protected = await writeSample();
    expect(await BackupArchive.isProtected(protected), isTrue);
    await expectLater(BackupArchive.readManifest(protected, null), throwsA(isA<RecoveryCodeRequiredException>()));
  });

  test('ohne Code: manipulierte Daten fallen trotzdem auf', () async {
    final open = File('${dir.path}/ohne-code.uheft');
    await BackupArchive.write(
      out: open,
      code: null,
      manifest: manifest,
      chunkSize: chunk,
      sources: [BackupSource('db/uheft.sqlite', source('db', 2500, 1))],
    );
    final bytes = open.readAsBytesSync();
    bytes[bytes.length - 40] ^= 0xff;
    open.writeAsBytesSync(bytes);
    await expectLater(
      BackupArchive.extract(open, null, Directory('${dir.path}/x')),
      throwsA(isA<CorruptBackupException>()),
    );
  });
}
