import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';

/// Fotografierte Heftseiten (die Dateien selbst verschlüsselt über `FileCrypto`).
/// Neue Seiten legt `ScanImportService` an.
class AttachmentsRepository {
  new(this._dao);

  final AttachmentsDao _dao;

  Stream<List<Attachment>> watchForChild(String childId, {String? examinationId}) =>
      _dao.watchForChild(childId, examinationId: examinationId);

  Future<void> remove(String id) => _dao.remove(id);
}

final attachmentsRepositoryProvider = Provider((ref) => AttachmentsRepository(ref.watch(daosProvider).attachments));

/// Seiten eines Kindes, optional nur einer Untersuchung: Schlüssel (childId, examinationId).
final attachmentsProvider = StreamProvider.autoDispose.family<List<Attachment>, (String, String?)>(
  (ref, key) => ref.watch(attachmentsRepositoryProvider).watchForChild(key.$1, examinationId: key.$2),
);

/// Entschlüsselt ein Bild nur im Arbeitsspeicher.
final decryptedImageProvider = FutureProvider.autoDispose.family<Uint8List, String>(
  (ref, fileName) => ref.watch(fileCryptoProvider).load(fileName),
);
