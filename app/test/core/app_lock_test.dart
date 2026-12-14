import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/security/app_lock.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/features/examination/data/attachments_repository.dart';
import 'package:uheft/features/examination/presentation/attachment_view.dart';

/// Biometrie, die jede Anfrage bestätigt, und merkt sich die Dialogtexte.
class _FakeAuth extends LocalAuthPlatform {
  final messages = <AuthMessages>[];
  int calls = 0;

  /// `false`: Entsperren wird abgelehnt (z. B. abgebrochen).
  bool accept = true;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    calls++;
    messages.addAll(authMessages);
    return accept;
  }

  @override
  Future<bool> isDeviceSupported() async => true;
}

/// Kleinstes gültiges PNG (1×1).
const _pixel = 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

void main() {
  late _FakeAuth auth;
  setUpAll(() => initializeDateFormatting('de'));
  setUp(() => LocalAuthPlatform.instance = auth = _FakeAuth());

  Future<void> pumpGate(WidgetTester tester, {required bool enabled, Widget child = const Text('Inhalt')}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appLockEnabledProvider.overrideWith((ref) => Stream.value(enabled))],
        child: MaterialApp(home: AppLockGate(child: child)),
      ),
    );
    // Stream liefern, Entsperrversuch abschließen (Fake-Biometrie bestätigt).
    if (auth.accept) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  testWidgets('nach Abbruch fragt die Sperre erst wieder auf Knopfdruck', (tester) async {
    auth.accept = false;
    await pumpGate(tester, enabled: true);
    await tester.pumpAndSettle();
    expect(auth.calls, 1);
    expect(find.text('Inhalt'), findsOneWidget, reason: 'liegt unter der Abdeckung');

    auth.accept = true;
    await tester.tap(find.text('Entsperren'));
    await tester.pumpAndSettle();
    expect(auth.calls, 2);
    expect(find.text('Entsperren'), findsNothing);
  });

  List<String> screenReaderLabels(WidgetTester tester) => [
    for (final node in tester.semantics.simulatedAccessibilityTraversal()) node.label,
  ];

  testWidgets('ohne App-Sperre wird nichts verdeckt – auch nicht im App-Umschalter', (tester) async {
    await pumpGate(tester, enabled: false);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    expect(find.text(Brand.appName), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  testWidgets('verdeckt: sichtbarer Scan gibt seine entschlüsselten Bytes frei', (tester) async {
    tester.view
      ..physicalSize = const Size(1080, 2400)
      ..devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final db = AppDatabase.memory();
    addTearDown(() => tester.runAsync(db.close));
    final daos = Daos(db, Hlc('t'));
    final attachment = (await tester.runAsync(() async {
      final child = await daos.children.create(firstName: 'Mia', birthDate: DateTime.utc(2026));
      final exam = await daos.examinations.ensure(child.id, 'U4');
      return await daos.attachments.add(childId: child.id, examinationId: exam.id, fileName: 'a.uhf', sha256: 'x');
    }))!;
    var loads = 0;
    var disposed = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appLockEnabledProvider.overrideWith((ref) => Stream.value(true)),
          decryptedImageProvider('a.uhf').overrideWith((ref) {
            loads++;
            ref.onDispose(() => disposed++);
            return Future.syncValue(base64Decode(_pixel));
          }),
        ],
        child: MaterialApp(
          home: const Scaffold(),
          builder: (context, child) => AppLockGate(child: child!),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => AttachmentViewer(attachment: attachment)));
    await tester.pumpAndSettle();
    expect(loads, 1);
    expect(disposed, 0);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    await tester.pump();
    expect(disposed, 1, reason: 'verdeckt hält niemand die Bytes');
    expect(find.byType(Image), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.pump();
    expect(loads, 2, reason: 'danach wird neu entschlüsselt');
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('mit App-Sperre: im App-Umschalter verdeckt, aber ohne Schloss', (tester) async {
    await pumpGate(tester, enabled: true);
    expect(find.text(Brand.appName), findsNothing, reason: 'nach dem Entsperren frei');
    // Eigene deutsche Texte im Systemdialog.
    expect(auth.messages.map((m) => m.args.values).expand((v) => v), contains('${Brand.appName} entsperren'));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text(Brand.appName), findsOneWidget);
    expect(find.byIcon(Icons.lock_rounded), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text(Brand.appName), findsNothing);
  });

  testWidgets('gesperrt: Inhalt weder für Screenreader noch per Tastatur erreichbar', (tester) async {
    auth.accept = false;
    final semantics = tester.ensureSemantics();
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpGate(
      tester,
      enabled: true,
      child: Scaffold(
        body: TextField(
          focusNode: focus,
          decoration: const InputDecoration(labelText: 'Geheim'),
        ),
      ),
    );
    expect(find.byIcon(Icons.lock_rounded), findsOneWidget);
    expect(screenReaderLabels(tester), isNot(contains('Geheim')));
    expect(screenReaderLabels(tester), contains('Entsperren'));
    focus.requestFocus();
    await tester.pump();
    expect(focus.hasFocus, isFalse);
    semantics.dispose();
  });

  testWidgets('nach dem Entsperren ist der Inhalt für Screenreader wieder da', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGate(tester, enabled: true);
    expect(screenReaderLabels(tester), contains('Inhalt'));
    // Im App-Umschalter verdeckt – dann auch nicht vorlesbar.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(screenReaderLabels(tester), isNot(contains('Inhalt')));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(screenReaderLabels(tester), contains('Inhalt'));
    semantics.dispose();
  });
}
