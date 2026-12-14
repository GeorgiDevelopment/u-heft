// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vaccinations_dao.dart';

// ignore_for_file: type=lint
mixin _$VaccinationsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChildrenTable get children => attachedDatabase.children;
  $VaccinationsTable get vaccinations => attachedDatabase.vaccinations;
  VaccinationsDaoManager get managers => VaccinationsDaoManager(this);
}

class VaccinationsDaoManager {
  final _$VaccinationsDaoMixin _db;
  VaccinationsDaoManager(this._db);
  $$ChildrenTableTableManager get children => $$ChildrenTableTableManager(_db.attachedDatabase, _db.children);
  $$VaccinationsTableTableManager get vaccinations =>
      $$VaccinationsTableTableManager(_db.attachedDatabase, _db.vaccinations);
}
