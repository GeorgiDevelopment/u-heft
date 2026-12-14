import 'package:drift/drift.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/sync_accessor.dart';
import 'package:uheft/core/db/tables.dart';
import 'package:uheft/core/sync/hlc.dart';

part 'settings_dao.g.dart';

/// Einstellungen (Schlüssel/Wert). Typisierter Zugriff über `AppSettings` (core/settings/app_settings.dart).
///
/// Fast alle gehören zum Gerät und werden nicht synchronisiert. Ausnahme sind Einstellungen, die zu den Daten
/// eines Kindes gehören ([isSynced]) – die landen mit [clock] in der Outbox.
@DriftAccessor(tables: [Settings])
class SettingsDao extends DatabaseAccessor<AppDatabase> with _$SettingsDaoMixin {
  new(super.attachedDatabase, [this.clock]);

  /// Ohne Uhr (z. B. beim Wiederherstellen) wird nichts protokolliert.
  final Hlc? clock;

  static const entity = 'setting';

  /// Einstellungen je Kind, die beide Eltern sehen sollen (siehe `AppSettings.skippedVaccinations`).
  static bool isSynced(String key) => key.startsWith('vaccinations_skipped_');

  Future<String?> read(String key) async =>
      (await (select(settings)..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Stream<String?> watch(String key) =>
      (select(settings)..where((s) => s.key.equals(key))).watchSingleOrNull().map((s) => s?.value);

  Future<void> write(String key, String value) => transaction(() async {
    await into(settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
    if (clock != null && isSynced(key)) {
      await writeOutbox(attachedDatabase, entity, key, 'upsert', {'value': value}, clock!.next());
    }
  });

  Future<void> remove(String key) => transaction(() async {
    final count = await (delete(settings)..where((s) => s.key.equals(key))).go();
    if (count > 0 && clock != null && isSynced(key)) {
      await writeOutbox(attachedDatabase, entity, key, 'delete', {'id': key}, clock!.next());
    }
  });

  Future<Map<String, String>> readAll() async => {for (final s in await select(settings).get()) s.key: s.value};
}
