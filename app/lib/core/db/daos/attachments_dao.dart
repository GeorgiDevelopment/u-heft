import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';

part 'attachments_dao.g.dart';

/// Verschlüsselte Heftseiten (nur Metadaten – die Bilder liegen in Dateien).
@DriftAccessor(tables: [Attachments])
class AttachmentsDao extends SyncAccessor with _$AttachmentsDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'attachment';

  Stream<List<Attachment>> watchForChild(String childId, {String? examinationId}) {
    final q = select(attachments)
      ..where((a) => a.childId.equals(childId) & a.deletedAt.isNull())
      ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]);
    if (examinationId != null) q.where((a) => a.examinationId.equals(examinationId));
    return q.watch();
  }

  Future<Attachment> add({
    required String childId,
    required String fileName,
    required String sha256,
    String? examinationId,
    String? pageType,
    String? ocrText,
  }) {
    final id = newId();
    final hlc = clock.next();
    return upsert(
      attachments,
      entity,
      id,
      AttachmentsCompanion.insert(
        id: id,
        createdAt: now(),
        updatedAt: hlc,
        childId: childId,
        examinationId: Value(examinationId),
        pageType: Value(pageType),
        fileName: fileName,
        sha256: sha256,
        ocrText: Value(ocrText),
      ),
      hlc,
    );
  }

  Future<void> remove(String id) => erase(attachments, entity, id);
}
