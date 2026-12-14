import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/features/scan/application/scan_import.dart';

void main() {
  late Directory dir;
  late AppDatabase db;
  late Daos daos;
  late FileCrypto files;
  late ScanImportService service;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('uheft_scan');
    db = AppDatabase.memory();
    daos = Daos(db, Hlc('t'));
    files = FileCrypto(Uint8List(32), Directory('${dir.path}/scans'));
    service = ScanImportService(daos, files);
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  File plainImage() => File('${dir.path}/seite.jpg')..writeAsBytesSync(List.filled(64, 7));

  List<FileSystemEntity> encrypted() => files.directory.existsSync() ? files.directory.listSync() : const [];

  test('Ergebnisseite: Datum, Körpermaße, verschlüsselter Anhang, Klartext gelöscht', () async {
    final child = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30));
    final image = plainImage();
    await service.storePage(
      childId: child.id,
      today: DateTime.utc(2026, 10, 4),
      page: PageImport(
        imagePath: image.path,
        pageType: 'U4/results',
        ocrText: 'U4 Ergebnisse',
        examId: 'U4',
        date: DateTime.utc(2026, 7, 20),
        isResultsPage: true,
        weight: '5890',
        length: '60',
        head: '41',
      ),
    );
    final exam = await daos.examinations.one(child.id, 'U4');
    expect(exam?.performedDate, DateTime.utc(2026, 7, 20));
    expect(exam?.source, 'scan');
    final m = await daos.measurements.forExamination(exam!.id);
    expect((m?.weightG, m?.lengthMm, m?.headMm), (5890, 600, 410));
    final attachments = await daos.attachments.watchForChild(child.id).first;
    expect(attachments.single.pageType, 'U4/results');
    expect(encrypted(), hasLength(1));
    expect(image.existsSync(), isFalse, reason: 'unverschlüsselte Kopie muss weg sein');
  });

  test('andere Seiten liefern keine Körpermaße', () async {
    final child = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30));
    await service.storePage(
      childId: child.id,
      today: DateTime.utc(2026, 10, 4),
      page: PageImport(imagePath: plainImage().path, pageType: 'U4/anamnesis', ocrText: '', examId: 'U4', weight: '1'),
    );
    final exam = await daos.examinations.one(child.id, 'U4');
    expect(await daos.measurements.forExamination(exam!.id), isNull);
  });

  test('Fehler beim Speichern: nichts in der Datenbank, keine verwaiste Datei, Klartext bleibt', () async {
    final image = plainImage();
    final before = await daos.outbox.pendingCount();
    await expectLater(
      service.storePage(
        childId: 'gibt-es-nicht', // verletzt den Fremdschlüssel
        today: DateTime.utc(2026, 10, 4),
        page: PageImport(imagePath: image.path, pageType: 'U4/results', ocrText: '', examId: 'U4'),
      ),
      throwsA(anything),
    );
    expect(await db.select(db.examinations).get(), isEmpty);
    expect(await db.select(db.attachments).get(), isEmpty);
    expect(await daos.outbox.pendingCount(), before);
    expect(encrypted(), isEmpty);
    expect(image.existsSync(), isTrue, reason: 'Seite kann erneut gespeichert werden');
  });
}
