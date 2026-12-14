import 'package:drift/drift.dart';
import 'package:uheft/core/db/daos/attachments_dao.dart';
import 'package:uheft/core/db/daos/examinations_dao.dart';
import 'package:uheft/core/db/daos/measurements_dao.dart';
import 'package:uheft/core/db/daos/notes_dao.dart';
import 'package:uheft/core/db/daos/stool_dao.dart';
import 'package:uheft/core/db/daos/teeth_dao.dart';
import 'package:uheft/core/db/daos/vaccination_appointments_dao.dart';
import 'package:uheft/core/db/daos/vaccinations_dao.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/domain/time/age.dart';

part 'children_dao.g.dart';

@DriftAccessor(tables: [Children])
class ChildrenDao extends SyncAccessor with _$ChildrenDaoMixin {
  new(super.attachedDatabase, super.clock, {super.uuid});

  static const entity = 'child';

  Stream<List<Child>> watchAll() =>
      (select(children)
            ..where((c) => c.deletedAt.isNull())
            ..orderBy([(c) => OrderingTerm.asc(c.birthDate)]))
          .watch();

  Future<Child?> byId(String id) => (select(children)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<Child> create({
    required String firstName,
    required DateTime birthDate,
    String lastName = '',
    String? sex,
    String? birthTime,
    int? gestationalWeeks,
    int? gestationalDays,
    int? colorValue,
  }) {
    final id = newId();
    final hlc = clock.next();
    return upsert(
      children,
      entity,
      id,
      ChildrenCompanion.insert(
        id: id,
        createdAt: now(),
        updatedAt: hlc,
        firstName: firstName.trim(),
        lastName: Value(lastName.trim()),
        birthDate: dateOnly(birthDate),
        sex: Value(sex),
        birthTime: Value(birthTime),
        gestationalWeeks: Value(gestationalWeeks),
        gestationalDays: Value(gestationalDays),
        colorValue: colorValue == null ? const Value.absent() : Value(colorValue),
      ),
      hlc,
    );
  }

  Future<Child> save(Child child) {
    final hlc = clock.next();
    return upsert(children, entity, child.id, child.copyWith(updatedAt: hlc), hlc);
  }

  /// Löscht das Kind mit allen Einträgen endgültig (eine Transaktion) und
  /// liefert die Namen seiner Scan-Dateien – die löscht der Aufrufer danach.
  Future<List<String>> remove(String id) => transaction(() async {
    final db = attachedDatabase;
    final scans =
        await (selectOnly(db.attachments)
              ..addColumns([db.attachments.fileName])
              ..where(db.attachments.childId.equals(id)))
            .map((row) => row.read(db.attachments.fileName)!)
            .get();
    final examIds = selectOnly(db.examinations)
      ..addColumns([db.examinations.id])
      ..where(db.examinations.childId.equals(id));
    // Erst was auf Untersuchungen verweist, dann die Untersuchungen, zuletzt das Kind.
    await eraseWhere(db.findings, ExaminationsDao.findingEntity, (f) => f.examinationId.isInQuery(examIds));
    await eraseWhere(db.measurements, MeasurementsDao.entity, (m) => m.childId.equals(id));
    await eraseWhere(db.attachments, AttachmentsDao.entity, (a) => a.childId.equals(id));
    await eraseWhere(db.notes, NotesDao.entity, (n) => n.childId.equals(id));
    await eraseWhere(db.stoolObservations, StoolDao.entity, (s) => s.childId.equals(id));
    await eraseWhere(db.teeth, TeethDao.entity, (t) => t.childId.equals(id));
    await eraseWhere(db.vaccinations, VaccinationsDao.entity, (v) => v.childId.equals(id));
    await eraseWhere(db.vaccinationAppointments, VaccinationAppointmentsDao.entity, (v) => v.childId.equals(id));
    await eraseWhere(db.examinations, ExaminationsDao.entity, (e) => e.childId.equals(id));
    // Einstellungen je Kind (siehe AppSettings.skippedVaccinations). Genauer Vergleich statt LIKE: Die ID kann vom
    // Familien-Sync kommen, und `_`/`%` wären dort Platzhalter, die fremde Schlüssel wie `app_lock` träfen.
    await (delete(db.settings)..where((s) => s.key.equals('vaccinations_skipped_$id'))).go();
    await erase(children, entity, id);
    return scans;
  });
}
