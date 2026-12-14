// Store-Screenshots aus Demo-Daten. Aufruf über tool/store_screenshots.sh –
// läuft im Simulator/Emulator, nimmt die Bildschirme in Store-Reihenfolge auf
// und lässt die Daten auf dem Gerät unberührt (Datenbank im Speicher,
// Schlüsselbund, Ordner und Benachrichtigungen als Fakes).
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uheft/app/app.dart';
import 'package:uheft/app/router.dart';
import 'package:uheft/core/backup/platform_backup_folder.dart';
import 'package:uheft/core/backup/recovery_code.dart';
import 'package:uheft/core/bootstrap.dart';
import 'package:uheft/core/db/daos.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/core/db/db_providers.dart';
import 'package:uheft/core/environment_providers.dart';
import 'package:uheft/core/notifications/notification_scheduler.dart';
import 'package:uheft/core/routing/routes.dart';
import 'package:uheft/core/security/file_crypto.dart';
import 'package:uheft/core/security/key_store.dart';
import 'package:uheft/core/sync/hlc.dart';
import 'package:uheft/core/time/today_provider.dart';
import 'package:uheft/features/backup/application/backup_providers.dart';
import 'package:uheft/features/scan/data/platform_recognizer.dart';
import 'package:uheft/features/scan/domain/ocr_types.dart';
import 'package:uheft/features/sync/data/peer_discovery.dart';
import 'package:uheft/features/sync/data/peers_repository.dart';

import '../test/helpers/fake_backup_folder.dart';
import '../test/helpers/fake_notification_scheduler.dart';
import 'demo_data.dart';

class _DemoCapture implements DocumentCapture {
  new(this.photo);

  final File photo;

  @override
  bool get cropsPages => true;

  @override
  Future<List<String>> camera() => gallery();

  @override
  Future<List<String>> gallery() async {
    // Kopie: die App löscht übernommene Fotos nach dem Speichern.
    final copy = await photo.copy('${photo.path}.${DateTime.now().microsecondsSinceEpoch}.png');
    return [copy.path];
  }

  @override
  Future<List<String>> lostPhotos() async => const [];
}

/// Keine echte Gerätesuche (unter iOS käme sonst die Rückfrage „Lokales Netzwerk“ ins Bild); das Demo-Handy wird
/// vor der Aufnahme von Hand „gefunden“.
class _DemoDiscovery implements PeerDiscovery {
  final found = StreamController<NearbyDevice>.broadcast();

  @override
  Stream<NearbyDevice> start({required String deviceId, required int port}) => found.stream;

  @override
  Future<void> stop() async {}
}

class _DemoRecognizer implements TextRecognizerService {
  @override
  Future<OcrResult> recognize(String imagePath) async => DemoData.u4Ocr;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Store-Screenshots', (tester) async {
    await initializeDateFormatting('de');
    FlutterSecureStorage.setMockInitialValues({});
    final tmp = await getTemporaryDirectory();
    final dir = Directory('${tmp.path}/store_screenshots')..createSync(recursive: true);
    final db = AppDatabase.memory();
    final daos = Daos(db, Hlc('demo'));
    final files = FileCrypto(Uint8List(32), Directory('${dir.path}/scans'));
    final keys = KeyStore();
    await keys.writeRecoveryCode(RecoveryCode.generate());
    // Ein erfundenes gekoppeltes Handy der Demo-Familie.
    await PeersRepository(keys).put(
      Peer(
        // Kleinste ID: Das Demo-Handy würde anrufen, die App wartet also ein paar Sekunden – genug für die Aufnahme.
        id: '000000000001',
        name: 'Handy Papa',
        publicKey: Uint8List(32),
        lastSyncAt: DemoData.today.add(const Duration(hours: 8, minutes: 12)),
      ),
    );
    await DemoData.fill(daos);
    final photo = await DemoData.renderU4Page(dir);
    final notifications = FakeNotificationScheduler(permission: true);
    final discovery = _DemoDiscovery();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          daosProvider.overrideWithValue(daos),
          fileCryptoProvider.overrideWithValue(files),
          appEnvironmentProvider.overrideWithValue(
            AppEnvironment(db: db, daos: daos, files: files, keys: keys, paths: AppPaths(dir, dir)),
          ),
          todayProvider.overrideWithValue(DemoData.today),
          backupFolderProvider.overrideWithValue(FakeBackupFolder(Directory('${dir.path}/ordner'), name: 'U-Heft')),
          appVersionProvider.overrideWithValue(() async => 'demo'),
          notificationSchedulerProvider.overrideWithValue(notifications),
          documentCaptureProvider.overrideWithValue(_DemoCapture(photo)),
          textRecognizerProvider.overrideWithValue(_DemoRecognizer()),
          peerDiscoveryProvider.overrideWithValue(discovery),
        ],
        child: const UheftApp(),
      ),
    );
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();

    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    GoRouterHelper router() => GoRouterHelper(ProviderScope.containerOf(tester.element(find.byType(Scaffold).first)));

    Future<void> shot(String name) async {
      await settle();
      await binding.takeScreenshot(name);
    }

    await settle();
    await shot('1_uebersicht');

    router().go(Routes.exams);
    await shot('2_vorsorge');

    router().push(Routes.exam('U4', tab: 0));
    await shot('3_ergebnis');

    router().go(Routes.overview);
    router().push(Routes.scan());
    await settle();
    await tester.tap(find.text('Aus Fotos wählen'));
    await settle();
    await tester.tap(find.text('Fertig – Seite erkennen'));
    await shot('4_scan');

    router().go(Routes.growth);
    await shot('5_wachstum');

    router().go(Routes.overview);
    router().push(Routes.vaccinations);
    await shot('6_impfungen');

    router().go(Routes.overview);
    router().push(Routes.settings);
    await shot('7_einstellungen');

    router().go(Routes.overview);
    router().push(Routes.familySync);
    discovery.found.add(const NearbyDevice(deviceId: '000000000001', hosts: ['127.0.0.1'], port: 9));
    await shot('8_familie');
  });
}

/// Navigation über den Router der App (ohne BuildContext eines Bildschirms).
class GoRouterHelper {
  new(this._container);

  final ProviderContainer _container;

  void go(String location) => _container.read(routerProvider).go(location);

  void push(String location) => _container.read(routerProvider).push(location);
}
