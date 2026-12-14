import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meta/meta.dart';
import 'package:uheft/core/db/db_providers.dart';

/// Eine Ein/Aus-Einstellung mit festem Schlüssel und Standardwert.
/// Gespeichert als `'1'`/`'0'` (so wie bisher die App-Sperre).
@immutable
class BoolSetting {
  const new(this.key, {this.defaultValue = false});

  final String key;
  final bool defaultValue;

  bool decode(String? raw) => raw == null ? defaultValue : raw == '1';

  String encode({required bool value}) => value ? '1' : '0';

  @override
  bool operator ==(Object other) => other is BoolSetting && other.key == key && other.defaultValue == defaultValue;

  @override
  int get hashCode => Object.hash(key, defaultValue);
}

/// Eine Text-Einstellung (z. B. JSON) mit festem Schlüssel.
@immutable
class TextSetting {
  const new(this.key);

  final String key;

  @override
  bool operator ==(Object other) => other is TextSetting && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// Alle Geräteeinstellungen an einer Stelle – Schlüssel nie umbenennen, sie
/// stehen in der Datenbank.
abstract final class AppSettings {
  static const appLock = BoolSetting('app_lock');

  /// Impfungen anzeigen (Standard: an, im Onboarding abwählbar).
  static const vaccinations = BoolSetting('feature_vaccinations', defaultValue: true);

  /// Masernschutz auf der Teilnahmekarte (nur auf ausdrücklichen Wunsch).
  static const measlesOnCard = BoolSetting('card_measles_proof');

  /// Impfungen je Impfstoff statt nach Terminen anzeigen.
  static const vaccinationsBySeries = BoolSetting('vaccinations_by_series');

  /// Impfserien, die Eltern für dieses Kind auslassen (JSON-Liste von Serien-IDs).
  /// Einstellungen je Kind enden immer auf `_<childId>` – `ChildrenDao.remove` entfernt sie mit dem Kind.
  static TextSetting skippedVaccinations(String childId) => TextSetting('vaccinations_skipped_$childId');

  /// Stand der automatischen Sicherung (JSON, `BackupStatus`).
  static const backupStatus = TextSetting('backup_status');

  /// Ausdrücklich erlaubt: sichern, obwohl kein Wiederherstellungscode eingerichtet ist (Datei ungeschützt).
  /// Gehört zu den Daten (kommt beim Wiederherstellen mit); ein eingerichteter Code geht immer vor.
  static const backupWithoutCode = BoolSetting('backup_without_code');

  /// Erinnerungen per Benachrichtigung (erst nach Zustimmung an).
  static const notifications = BoolSetting('notifications_enabled');

  /// Angebot „Erinnerungen einschalten“ in der Übersicht abgelehnt.
  static const notificationsOfferDismissed = BoolSetting('notifications_offer_dismissed');

  /// Gehören zu diesem Gerät, nicht zu den Daten: werden nach einer
  /// Wiederherstellung entfernt und lösen keine neue Sicherung aus.
  static const deviceLocalKeys = {'backup_status', 'notifications_enabled', 'notifications_offer_dismissed'};

  /// Ebenfalls gerätelokal: alles des Familien-Syncs (Kennung der Outbox, wie weit die anderen Handys bekannt
  /// sind). Nach einer Wiederherstellung fehlen sie – dann gleichen die Handys wieder alles ab.
  static const deviceLocalPrefixes = {'sync_'};

  static bool isDeviceLocal(String key) => deviceLocalKeys.contains(key) || deviceLocalPrefixes.any(key.startsWith);
}

/// Aktueller Wert einer Ein/Aus-Einstellung (fehlt sie, gilt der Standardwert).
final boolSettingProvider = StreamProvider.family<bool, BoolSetting>(
  (ref, setting) => ref.watch(settingsDaoProvider).watch(setting.key).map(setting.decode),
);

/// Wert ohne Ladezustand: solange die Datenbank noch lädt, gilt der Standard.
bool watchBool(WidgetRef ref, BoolSetting setting) =>
    ref.watch(boolSettingProvider(setting)).value ?? setting.defaultValue;

Future<void> writeBoolSetting(WidgetRef ref, BoolSetting setting, {required bool value}) =>
    ref.read(settingsDaoProvider).write(setting.key, setting.encode(value: value));

final textSettingProvider = StreamProvider.family<String?, TextSetting>(
  (ref, setting) => ref.watch(settingsDaoProvider).watch(setting.key),
);
