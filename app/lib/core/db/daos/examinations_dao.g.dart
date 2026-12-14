// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'examinations_dao.dart';

// ignore_for_file: type=lint
mixin _$ExaminationsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChildrenTable get children => attachedDatabase.children;
  $ExaminationsTable get examinations => attachedDatabase.examinations;
  $FindingsTable get findings => attachedDatabase.findings;
  ExaminationsDaoManager get managers => ExaminationsDaoManager(this);
}

class ExaminationsDaoManager {
  final _$ExaminationsDaoMixin _db;
  ExaminationsDaoManager(this._db);
  $$ChildrenTableTableManager get children => $$ChildrenTableTableManager(_db.attachedDatabase, _db.children);
  $$ExaminationsTableTableManager get examinations =>
      $$ExaminationsTableTableManager(_db.attachedDatabase, _db.examinations);
  $$FindingsTableTableManager get findings => $$FindingsTableTableManager(_db.attachedDatabase, _db.findings);
}
