import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';

part 'notes_dao.g.dart';

/// Fragen und Notizen für die Praxis.
@DriftAccessor(tables: [Notes])
class NotesDao extends SyncAccessor with _$NotesDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'note';

  Stream<List<Note>> watchForChild(String childId) =>
      (select(notes)
            ..where((n) => n.childId.equals(childId) & n.deletedAt.isNull())
            ..orderBy([(n) => OrderingTerm.asc(n.done), (n) => OrderingTerm.desc(n.createdAt)]))
          .watch();

  Future<Note> add(String childId, String body, {String? examId}) {
    final id = newId();
    final hlc = clock.next();
    return upsert(
      notes,
      entity,
      id,
      NotesCompanion.insert(
        id: id,
        createdAt: now(),
        updatedAt: hlc,
        childId: childId,
        body: body.trim(),
        examId: Value(examId),
      ),
      hlc,
    );
  }

  Future<Note> save(Note note) {
    final hlc = clock.next();
    return upsert(notes, entity, note.id, note.copyWith(updatedAt: hlc), hlc);
  }

  Future<void> remove(String id) => erase(notes, entity, id);
}
