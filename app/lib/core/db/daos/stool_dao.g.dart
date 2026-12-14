// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stool_dao.dart';

// ignore_for_file: type=lint
mixin _$StoolDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChildrenTable get children => attachedDatabase.children;
  $StoolObservationsTable get stoolObservations => attachedDatabase.stoolObservations;
  StoolDaoManager get managers => StoolDaoManager(this);
}

class StoolDaoManager {
  final _$StoolDaoMixin _db;
  StoolDaoManager(this._db);
  $$ChildrenTableTableManager get children => $$ChildrenTableTableManager(_db.attachedDatabase, _db.children);
  $$StoolObservationsTableTableManager get stoolObservations =>
      $$StoolObservationsTableTableManager(_db.attachedDatabase, _db.stoolObservations);
}
