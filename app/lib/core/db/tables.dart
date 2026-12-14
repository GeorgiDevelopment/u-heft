import 'package:drift/drift.dart';

/// Spalten, die jede synchronisierbare Tabelle hat.
mixin SyncColumns on Table {
  /// UUIDv7 – zeitlich sortierbar, offline erzeugbar.
  TextColumn get id => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// HLC-Zeitstempel der letzten Änderung (siehe `hlc.dart`).
  TextColumn get updatedAt => text()();

  /// Wird nicht mehr gesetzt: Gelöscht wird endgültig, für den Sync bleibt ein Löschvermerk
  /// ohne Inhalt in der Outbox (siehe `SyncAccessor.erase`). Altdaten räumt `Daos.purgeDeleted` weg.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('Child')
class Children extends Table with SyncColumns {
  TextColumn get firstName => text()();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  DateTimeColumn get birthDate => dateTime()();

  /// `HH:mm`
  TextColumn get birthTime => text().nullable()();

  /// `m`, `f`, `d`
  TextColumn get sex => text().nullable()();
  IntColumn get gestationalWeeks => integer().nullable()();
  IntColumn get gestationalDays => integer().nullable()();
  IntColumn get colorValue => integer().withDefault(const Constant(0xFFF2C230))();
}

@DataClassName('Examination')
@TableIndex(name: 'idx_exam_child', columns: {#childId, #examId})
class Examinations extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();

  /// ID aus `exam_catalog.dart`, z. B. `U4`.
  TextColumn get examId => text()();
  DateTimeColumn get plannedDate => dateTime().nullable()();
  TextColumn get plannedTime => text().nullable()();
  DateTimeColumn get performedDate => dateTime().nullable()();
  BoolColumn get declined => boolean().withDefault(const Constant(false))();
  TextColumn get practiceName => text().nullable()();

  /// Gesamtergebnis: `true` = „keine Auffälligkeiten“ angekreuzt.
  BoolColumn get noFindings => boolean().nullable()();
  TextColumn get findingsText => text().nullable()();
  TextColumn get measuresText => text().nullable()();
  TextColumn get relevantHistory => text().nullable()();
  BoolColumn get developmentAgeAppropriate => boolean().nullable()();
  BoolColumn get vaccinationComplete => boolean().nullable()();
  TextColumn get missingVaccinations => text().nullable()();
  BoolColumn get vitaminKGiven => boolean().nullable()();
  TextColumn get remarks => text().nullable()();
  DateTimeColumn get nextVaccinationDate => dateTime().nullable()();

  /// `manual` oder `scan`
  TextColumn get source => text().withDefault(const Constant('manual'))();
}

/// Einzelne angekreuzte/ausgefüllte Felder aus dem Formular-Katalog.
@DataClassName('Finding')
@TableIndex(name: 'idx_findings_item', columns: {#examinationId, #itemId}, unique: true)
class Findings extends Table with SyncColumns {
  TextColumn get examinationId => text().references(Examinations, #id)();

  /// Item-ID aus `form_catalog.dart`.
  TextColumn get itemId => text()();

  /// JSON-kodierter Wert (bool, String, num).
  TextColumn get value => text()();
}

@DataClassName('Measurement')
@TableIndex(name: 'idx_meas_child', columns: {#childId, #date})
class Measurements extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();
  TextColumn get examinationId => text().nullable().references(Examinations, #id)();
  DateTimeColumn get date => dateTime()();

  /// Ganzzahlige Einheiten vermeiden Rundungsfehler.
  IntColumn get weightG => integer().nullable()();
  IntColumn get lengthMm => integer().nullable()();
  IntColumn get headMm => integer().nullable()();
}

@DataClassName('Attachment')
class Attachments extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();
  TextColumn get examinationId => text().nullable().references(Examinations, #id)();

  /// Erkannter Seitentyp, z. B. `U4/results`.
  TextColumn get pageType => text().nullable()();

  /// Relativer Pfad der verschlüsselten Bilddatei.
  TextColumn get fileName => text()();
  TextColumn get sha256 => text()();
  TextColumn get ocrText => text().nullable()();
}

@DataClassName('Note')
class Notes extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();
  TextColumn get examId => text().nullable()();
  TextColumn get body => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
}

@DataClassName('StoolObservation')
class StoolObservations extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();
  DateTimeColumn get date => dateTime()();

  /// Feld der Stuhlfarbkarte 1–7 (5–7 = auffällig).
  IntColumn get colorIndex => integer()();
  TextColumn get comment => text().nullable()();
}

@DataClassName('Tooth')
class Teeth extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();

  /// FDI-Nummer der Milchzähne 51–85.
  IntColumn get fdi => integer()();
  DateTimeColumn get eruptedDate => dateTime().nullable()();
}

/// Eingetragene Impfungen (seit Schema v2). Eine Zeile je gegebenem Standard-Impfstoff
/// (seit v4 nur noch `Vaccines`, keine freien Antigen-Kombinationen).
@DataClassName('Vaccination')
@TableIndex(name: 'idx_vacc_child', columns: {#childId, #date})
class Vaccinations extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();
  DateTimeColumn get date => dateTime()();

  /// ID aus `Vaccines` (`vaccination_catalog.dart`), z. B. `six_in_one` – nie umbenennen.
  TextColumn get vaccine => text()();
  TextColumn get productName => text().nullable()();

  /// Chargennummer aus dem Impfausweis.
  TextColumn get batchNumber => text().nullable()();
  TextColumn get practiceName => text().nullable()();
  TextColumn get note => text().nullable()();

  /// `manual` (später ggf. `scan`)
  TextColumn get source => text().withDefault(const Constant('manual'))();
}

/// Eingetragene Impftermine (seit Schema v3). Ein Termin deckt die jeweils
/// nächste Dosis einer oder mehrerer Impfserien ab.
@DataClassName('VaccinationAppointment')
@TableIndex(name: 'idx_vacc_appt_child', columns: {#childId, #date})
class VaccinationAppointments extends Table with SyncColumns {
  TextColumn get childId => text().references(Children, #id)();
  DateTimeColumn get date => dateTime()();

  /// `HH:mm`
  TextColumn get time => text().nullable()();

  /// JSON-Liste `"<Serien-ID>:<Dosis>"` aus `vaccination_catalog.dart`, z. B. `["six_in_one:2","pneumo:2"]`.
  TextColumn get doses => text()();
  TextColumn get practiceName => text().nullable()();
  TextColumn get note => text().nullable()();
}

/// Änderungsprotokoll für den Sync – je Datensatz nur der letzte Stand bzw. ein Löschvermerk.
@DataClassName('OutboxEntry')
@TableIndex(name: 'idx_outbox_pending', columns: {#synced, #seq})
@TableIndex(name: 'idx_outbox_entity', columns: {#entity, #entityId})
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();

  /// `upsert` oder `delete`
  TextColumn get op => text()();
  TextColumn get payload => text()();
  TextColumn get hlc => text()();

  /// Felder, deren letzte Änderung älter ist als [hlc] (JSON `{feld: hlc}`, seit v5) – Grundlage für
  /// Last-Writer-Wins pro Feld. Fehlt ein Feld, gilt [hlc].
  TextColumn get fieldHlc => text().nullable()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();
}

@DataClassName('Setting')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
