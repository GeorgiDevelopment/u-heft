import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';

/// Beobachtungen zur Stuhlfarbe.
class StoolRepository {
  new(this._dao);

  final StoolDao _dao;

  Stream<List<StoolObservation>> watchForChild(String childId) => _dao.watchForChild(childId);

  Future<void> add(String childId, DateTime date, int colorIndex, {String? comment}) =>
      _dao.add(childId, date, colorIndex, comment: comment);

  Future<void> update(StoolObservation observation, {required DateTime date, required int colorIndex}) =>
      _dao.save(observation.copyWith(date: date, colorIndex: colorIndex));

  Future<void> remove(String id) => _dao.remove(id);
}

final stoolRepositoryProvider = Provider((ref) => StoolRepository(ref.watch(daosProvider).stool));

final stoolProvider = StreamProvider.family<List<StoolObservation>, String>(
  (ref, childId) => ref.watch(stoolRepositoryProvider).watchForChild(childId),
);
