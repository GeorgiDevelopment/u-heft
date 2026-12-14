// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teeth_dao.dart';

// ignore_for_file: type=lint
mixin _$TeethDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChildrenTable get children => attachedDatabase.children;
  $TeethTable get teeth => attachedDatabase.teeth;
  TeethDaoManager get managers => TeethDaoManager(this);
}

class TeethDaoManager {
  final _$TeethDaoMixin _db;
  TeethDaoManager(this._db);
  $$ChildrenTableTableManager get children => $$ChildrenTableTableManager(_db.attachedDatabase, _db.children);
  $$TeethTableTableManager get teeth => $$TeethTableTableManager(_db.attachedDatabase, _db.teeth);
}
