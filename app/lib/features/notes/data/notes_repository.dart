import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';

/// Fragen und Notizen für die Praxis.
class NotesRepository {
  new(this._dao);

  final NotesDao _dao;

  Stream<List<Note>> watchForChild(String childId) => _dao.watchForChild(childId);

  /// Leere Texte werden nicht gespeichert.
  Future<void> add(String childId, String body, {String? examId}) async {
    if (body.trim().isEmpty) return;
    await _dao.add(childId, body, examId: examId);
  }

  Future<void> setDone(Note note, {required bool done}) => _dao.save(note.copyWith(done: done));

  /// Text ändern; leerer Text löscht die Notiz.
  Future<void> updateBody(Note note, String body) =>
      body.trim().isEmpty ? _dao.remove(note.id) : _dao.save(note.copyWith(body: body.trim()));

  Future<void> remove(String id) => _dao.remove(id);
}

final notesRepositoryProvider = Provider((ref) => NotesRepository(ref.watch(daosProvider).notes));

final notesProvider = StreamProvider.family<List<Note>, String>(
  (ref, childId) => ref.watch(notesRepositoryProvider).watchForChild(childId),
);
