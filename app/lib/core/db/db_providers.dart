import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uheft/core/db/daos.dart';

/// Alle DAOs der geöffneten Datenbank. Wird von `AppRoot` nach dem Öffnen gesetzt
/// (in Tests: `Daos(AppDatabase.memory(), Hlc('test'))`).
///
/// Nur für `data/` (Repositories) und `application/` (Use-Cases über mehrere Tabellen);
/// Bildschirme lesen und schreiben über die Repositories ihres Features.
final daosProvider = Provider<Daos>((ref) => throw UnimplementedError('override in AppRoot'));

final settingsDaoProvider = Provider((ref) => ref.watch(daosProvider).settings);
