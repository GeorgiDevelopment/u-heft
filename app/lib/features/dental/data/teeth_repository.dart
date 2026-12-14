import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';

/// Durchgebrochene Zähne (FDI-Schema).
class TeethRepository {
  new(this._dao);

  final TeethDao _dao;

  Stream<List<Tooth>> watchForChild(String childId) => _dao.watchForChild(childId);

  /// [date] = `null`: Zahn wieder als nicht durchgebrochen markieren.
  Future<void> setErupted(String childId, int fdi, DateTime? date) => _dao.setErupted(childId, fdi, date);
}

final teethRepositoryProvider = Provider((ref) => TeethRepository(ref.watch(daosProvider).teeth));

final teethProvider = StreamProvider.family<List<Tooth>, String>(
  (ref, childId) => ref.watch(teethRepositoryProvider).watchForChild(childId),
);
