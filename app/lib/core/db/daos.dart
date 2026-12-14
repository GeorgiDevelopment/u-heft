import 'package:drift/drift.dart';
import 'package:uheft/core/db/daos/attachments_dao.dart';
import 'package:uheft/core/db/daos/children_dao.dart';
import 'package:uheft/core/db/daos/examinations_dao.dart';
import 'package:uheft/core/db/daos/measurements_dao.dart';
import 'package:uheft/core/db/daos/notes_dao.dart';
import 'package:uheft/core/db/daos/outbox_dao.dart';
import 'package:uheft/core/db/daos/settings_dao.dart';
import 'package:uheft/core/db/daos/stool_dao.dart';
import 'package:uheft/core/db/daos/teeth_dao.dart';
import 'package:uheft/core/db/daos/vaccination_appointments_dao.dart';
import 'package:uheft/core/db/daos/vaccinations_dao.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_apply.dart';
import 'package:uheft/core/sync/hlc.dart';

export 'daos/attachments_dao.dart';
export 'daos/children_dao.dart';
export 'daos/examinations_dao.dart';
export 'daos/measurements_dao.dart';
export 'daos/notes_dao.dart';
export 'daos/outbox_dao.dart';
export 'daos/settings_dao.dart';
export 'daos/stool_dao.dart';
export 'daos/teeth_dao.dart';
export 'daos/vaccination_appointments_dao.dart';
export 'daos/vaccinations_dao.dart';
export 'model_extensions.dart';
export 'sync_apply.dart' show SyncApply, SyncApplyResult, SyncChange;

/// Alle Datenzugriffe auf eine Datenbank – mit derselben Uhr, damit die
/// HLC-Zeitstempel über alle Tabellen monoton bleiben.
class Daos {
  new(this.db, Hlc clock)
    : children = ChildrenDao(db, clock),
      examinations = ExaminationsDao(db, clock),
      measurements = MeasurementsDao(db, clock),
      attachments = AttachmentsDao(db, clock),
      notes = NotesDao(db, clock),
      stool = StoolDao(db, clock),
      teeth = TeethDao(db, clock),
      vaccinations = VaccinationsDao(db, clock),
      vaccinationAppointments = VaccinationAppointmentsDao(db, clock),
      settings = SettingsDao(db, clock),
      outbox = OutboxDao(db) {
    sync = SyncApply(db, clock, children);
  }

  final AppDatabase db;
  final ChildrenDao children;
  final ExaminationsDao examinations;
  final MeasurementsDao measurements;
  final AttachmentsDao attachments;
  final NotesDao notes;
  final StoolDao stool;
  final TeethDao teeth;
  final VaccinationsDao vaccinations;
  final VaccinationAppointmentsDao vaccinationAppointments;
  final SettingsDao settings;
  final OutboxDao outbox;

  /// Änderungen anderer Geräte zusammenführen.
  late final SyncApply sync;

  /// Mehrere Schreibvorgänge atomar ausführen (Drift verschachtelt Transaktionen).
  Future<T> transaction<T>(Future<T> Function() action) => db.transaction(action);

  /// Räumt Altlasten bis Version 0.5.0 auf: Damals wurde nur per Tombstone
  /// gelöscht, die Einträge entfernter Kinder blieben stehen, und die Outbox
  /// sammelte jeden früheren Stand. Danach gibt es keine gelöschten Inhalte
  /// mehr in der Datenbank. Liefert `true`, wenn etwas entfernt wurde.
  Future<bool> purgeDeleted() => transaction(() async {
    var removed = 0;
    final gone =
        await (db.selectOnly(db.children)
              ..addColumns([db.children.id])
              ..where(db.children.deletedAt.isNotNull()))
            .map((row) => row.read(db.children.id)!)
            .get();
    for (final id in gone) {
      await children.remove(id);
      removed++;
    }
    removed += await examinations.eraseWhere(
      db.findings,
      ExaminationsDao.findingEntity,
      (t) => t.deletedAt.isNotNull(),
    );
    removed += await measurements.eraseWhere(db.measurements, MeasurementsDao.entity, (t) => t.deletedAt.isNotNull());
    removed += await attachments.eraseWhere(db.attachments, AttachmentsDao.entity, (t) => t.deletedAt.isNotNull());
    removed += await notes.eraseWhere(db.notes, NotesDao.entity, (t) => t.deletedAt.isNotNull());
    removed += await stool.eraseWhere(db.stoolObservations, StoolDao.entity, (t) => t.deletedAt.isNotNull());
    removed += await teeth.eraseWhere(db.teeth, TeethDao.entity, (t) => t.deletedAt.isNotNull());
    removed += await vaccinations.eraseWhere(db.vaccinations, VaccinationsDao.entity, (t) => t.deletedAt.isNotNull());
    removed += await vaccinationAppointments.eraseWhere(
      db.vaccinationAppointments,
      VaccinationAppointmentsDao.entity,
      (t) => t.deletedAt.isNotNull(),
    );
    // Je Datensatz nur den letzten Outbox-Eintrag behalten.
    removed += await db.customUpdate(
      'DELETE FROM outbox WHERE seq NOT IN (SELECT MAX(seq) FROM outbox GROUP BY entity, entity_id)',
      updates: {db.outbox},
      updateKind: UpdateKind.delete,
    );
    return removed > 0;
  });
}
