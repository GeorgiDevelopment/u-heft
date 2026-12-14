import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';

/// Kinder und das gerade gewählte Kind.
class ChildrenRepository {
  new(this._children, this._settings);

  /// Einstellung mit der ID des zuletzt gewählten Kindes (gerätelokal, nicht in der Sicherung).
  static const selectedChildKey = 'selected_child';

  final ChildrenDao _children;
  final SettingsDao _settings;

  Stream<List<Child>> watchAll() => _children.watchAll();

  Future<Child?> byId(String id) => _children.byId(id);

  Future<Child> create({
    required String firstName,
    required DateTime birthDate,
    String lastName = '',
    String? sex,
    String? birthTime,
    int? gestationalWeeks,
    int? gestationalDays,
    int? colorValue,
  }) => _children.create(
    firstName: firstName,
    birthDate: birthDate,
    lastName: lastName,
    sex: sex,
    birthTime: birthTime,
    gestationalWeeks: gestationalWeeks,
    gestationalDays: gestationalDays,
    colorValue: colorValue,
  );

  Future<Child> save(Child child) => _children.save(child);

  Stream<String?> watchSelectedId() => _settings.watch(selectedChildKey);

  Future<void> select(String childId) => _settings.write(selectedChildKey, childId);
}

final childrenRepositoryProvider = Provider((ref) {
  final daos = ref.watch(daosProvider);
  return ChildrenRepository(daos.children, daos.settings);
});

final childrenProvider = StreamProvider<List<Child>>((ref) => ref.watch(childrenRepositoryProvider).watchAll());

/// Zuletzt gewähltes Kind – direkt aus der Datenbank beobachtet, damit Auswahl
/// und Anzeige nie auseinanderlaufen.
final selectedChildIdProvider = StreamProvider<String?>(
  (ref) => ref.watch(childrenRepositoryProvider).watchSelectedId(),
);
