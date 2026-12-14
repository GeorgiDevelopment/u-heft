// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vaccination_appointments_dao.dart';

// ignore_for_file: type=lint
mixin _$VaccinationAppointmentsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChildrenTable get children => attachedDatabase.children;
  $VaccinationAppointmentsTable get vaccinationAppointments => attachedDatabase.vaccinationAppointments;
  VaccinationAppointmentsDaoManager get managers => VaccinationAppointmentsDaoManager(this);
}

class VaccinationAppointmentsDaoManager {
  final _$VaccinationAppointmentsDaoMixin _db;
  VaccinationAppointmentsDaoManager(this._db);
  $$ChildrenTableTableManager get children => $$ChildrenTableTableManager(_db.attachedDatabase, _db.children);
  $$VaccinationAppointmentsTableTableManager get vaccinationAppointments =>
      $$VaccinationAppointmentsTableTableManager(_db.attachedDatabase, _db.vaccinationAppointments);
}
