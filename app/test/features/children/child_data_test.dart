import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/features/children/application/child_data.dart';
import 'package:uheft/features/children/application/current_child.dart';
import 'package:uheft/features/children/data/children_repository.dart';
import 'package:uheft/features/examination/data/examinations_repository.dart';

void main() {
  late AppDatabase db;
  late Daos daos;
  late Child mia;
  late Child ben;

  setUp(() async {
    db = AppDatabase.memory();
    daos = Daos(db, Hlc('t'));
    mia = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2024));
    ben = await daos.children.create(firstName: 'Ben', birthDate: DateTime.utc(2026));
  });

  tearDown(() => db.close());

  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));

  ProviderContainer container(List<Object> extra) {
    final c = ProviderContainer(overrides: [daosProvider.overrideWithValue(daos), ...extra.cast()]);
    addTearDown(c.dispose);
    return c;
  }

  test('solange die Auswahl fehlt, gilt kein Kind – nie vorübergehend das erste', () async {
    final selection = StreamController<String?>();
    addTearDown(selection.close);
    final c = container([selectedChildIdProvider.overrideWith((ref) => selection.stream)]);
    final seen = <String?>[];
    c.listen(currentChildProvider, (_, next) => seen.add(next?.id), fireImmediately: true);

    await settle();
    expect(c.read(currentChildProvider), isNull);
    expect(c.read(childDataProvider).hasValue, isFalse);

    selection.add(ben.id);
    await settle();
    expect(c.read(currentChildProvider)?.id, ben.id);
    expect(seen, isNot(contains(mia.id)));
  });

  test('ohne Auswahl das erste Kind, auch wenn sie sich nicht lesen lässt', () async {
    final c = container([selectedChildIdProvider.overrideWith((ref) => Stream<String?>.error(StateError('kaputt')))])
      ..listen(currentChildProvider, (_, _) {});
    await settle();
    expect(c.read(currentChildProvider)?.id, mia.id, reason: 'nach Geburtsdatum das älteste');
  });

  test('alles gelesen: Daten sind da', () async {
    final c = container(const [])..listen(childDataProvider, (_, _) {});
    expect(c.read(childDataProvider).hasValue, isFalse, reason: 'beim ersten Lesen noch nicht');
    await settle();
    expect(c.read(childDataProvider).hasValue, isTrue);
    expect(c.read(childDataProvider).hasError, isFalse);
  });

  test('ein Lesefehler kommt an und wird nicht zur leeren Liste', () async {
    await daos.children.create(firstName: 'Zoe', birthDate: DateTime.utc(2020));
    final children = await daos.children.watchAll().first;
    final c = container([
      examinationsProvider(children.first.id)
          .overrideWith((ref) => Stream<List<Examination>>.error(StateError('kaputt'))),
    ])..listen(childDataProvider, (_, _) {});
    await settle();
    expect(c.read(childDataProvider).hasError, isTrue);
  });
}
