import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/app/app.dart';
import 'package:uheft/app/app_root.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/security/key_store.dart';

import '../helpers/fake_notification_scheduler.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
    }
  }

  /// Das Öffnen der verschlüsselten Datenbank dauert unter Last länger – auf das Ergebnis warten (höchstens ~5 s).
  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
  }

  testWidgets('Neustart schließt die Datenbank, öffnet neu und übergibt den Hinweis', (tester) async {
    final dir = Directory.systemTemp.createTempSync('uheft_root');
    addTearDown(() => dir.deleteSync(recursive: true));
    final paths = AppPaths(dir, dir);
    final opened = <AppEnvironment>[];
    Future<AppEnvironment> open() async {
      final env = await Bootstrap(paths, KeyStore(), inBackground: false).open();
      opened.add(env);
      return env;
    }

    await tester.pumpWidget(
      AppRoot(open: open, overrides: [notificationSchedulerProvider.overrideWithValue(FakeNotificationScheduler())]),
    );
    await settle(tester);
    expect(find.text('Kind anlegen'), findsOneWidget);
    expect(opened, hasLength(1));

    var container = ProviderScope.containerOf(tester.element(find.byType(UheftApp)));
    AppEnvironment? closed;
    var done = false;
    unawaited(
      container
          .read(appRestartProvider)((env) async {
            closed = env;
            return StartupNotice.restored;
          })
          .then((_) => done = true),
    );
    // Der Neustart wartet auf einen Frame – also pumpen, bis er fertig ist.
    // Drift räumt Streams zeitverzögert auf – deshalb auch Fake-Zeit vorrücken.
    for (var i = 0; i < 50 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
    await settle(tester);
    expect(done, isTrue);

    expect(closed, same(opened.first));
    expect(opened, hasLength(2));
    final error = await tester.runAsync(() async {
      try {
        await opened.first.daos.outbox.maxSeq();
        return null;
      } on Object catch (e) {
        return e;
      }
    });
    expect(error, isNotNull, reason: 'alte Datenbank ist geschlossen');

    // Der Hinweis erscheint einmal als SnackBar und ist danach verbraucht.
    expect(find.text('Sicherung wiederhergestellt.'), findsOneWidget);
    container = ProviderScope.containerOf(tester.element(find.byType(UheftApp)));
    expect(container.read(startupNoticeProvider), StartupNotice.none);
    expect(find.text('Kind anlegen'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }
  });

  testWidgets('Fehler beim Öffnen zeigt den Startfehler', (tester) async {
    await tester.pumpWidget(AppRoot(open: () async => throw StateError('kaputt')));
    await settle(tester);
    expect(find.text('Die geschützten Daten konnten nicht geöffnet werden.'), findsOneWidget);
  });

  group('Daten ohne Schlüssel', () {
    late Directory dir;
    late AppPaths paths;

    // Außerhalb von testWidgets (echte Zeit): Gerät mit Daten, dann „übertragen“ –
    // die Datenbank bleibt, der Schlüsselbund ist leer.
    setUp(() async {
      dir = Directory.systemTemp.createTempSync('uheft_root_keys');
      paths = AppPaths(Directory('${dir.path}/support')..createSync(), Directory('${dir.path}/tmp')..createSync());
      final env = await Bootstrap(paths, KeyStore(), inBackground: false).open();
      await env.daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026, 3, 30), sex: 'f');
      await env.dispose();
      FlutterSecureStorage.setMockInitialValues({});
    });
    tearDown(() => dir.deleteSync(recursive: true));

    testWidgets('Erklärung statt Startfehler, Neubeginn öffnet leer', (tester) async {
      await tester.pumpWidget(
        AppRoot(
          open: () => Bootstrap(paths, KeyStore(), inBackground: false).open(),
          discardData: paths.discardData,
          overrides: [notificationSchedulerProvider.overrideWithValue(FakeNotificationScheduler())],
        ),
      );
      await waitFor(tester, find.text(DataKeysMissingApp.title));
      expect(find.text(DataKeysMissingApp.title), findsOneWidget);
      expect(paths.database.existsSync(), isTrue, reason: 'nichts wird ungefragt gelöscht');

      await tester.tap(find.text('Neu beginnen'));
      await settle(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Neu beginnen').last);
      await waitFor(tester, find.text('Kind anlegen'));
      expect(find.text('Kind anlegen'), findsOneWidget);
      expect(paths.database.existsSync(), isTrue, reason: 'neue, leere Datenbank');

      await tester.pumpWidget(const SizedBox.shrink());
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
    });
  });

  test('Zwischendateien: geteilte PDFs sofort, Übriges nach einem Tag', () async {
    final tmp = Directory.systemTemp.createTempSync('uheft_tmp');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final share = Directory('${tmp.path}/share')..createSync();
    File('${share.path}/U-Heft_Mia.pdf').writeAsStringSync('pdf');
    // iOS: Das Druck-Plugin legt geteilte PDFs direkt in `tmp/`; share_plus kopiert in `share_plus/`.
    final iosPdf = File('${tmp.path}/Teilnahmekarte_Mia.pdf')..writeAsStringSync('pdf');
    final sharePlus = Directory('${tmp.path}/share_plus')..createSync();
    File('${sharePlus.path}/U-Heft-Sicherung.uheft').writeAsStringSync('x');
    final sharePdf = Directory('${tmp.path}/share_pdf')..createSync();
    File('${sharePdf.path}/U-Heft_Mia.pdf').writeAsStringSync('pdf');
    final old = File('${tmp.path}/alt.jpg')
      ..writeAsStringSync('x')
      ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 2)));
    final fresh = File('${tmp.path}/neu.jpg')..writeAsStringSync('x');
    await cleanTemp(tmp);
    expect(share.existsSync(), isFalse);
    expect(iosPdf.existsSync(), isFalse);
    expect(sharePlus.existsSync(), isFalse);
    expect(sharePdf.existsSync(), isFalse);
    expect(old.existsSync(), isFalse);
    expect(fresh.existsSync(), isTrue, reason: 'laufende Aufnahme überdauert den Neustart');
  });
}
