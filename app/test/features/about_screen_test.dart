import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/features/settings/presentation/about_screen.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeLauncher extends UrlLauncherPlatform with MockPlatformInterfaceMixin {
  final opened = <String>[];
  bool result = true;
  bool fails = false;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    expect(options.mode, PreferredLaunchMode.externalApplication);
    if (fails) throw PlatformException(code: 'ACTIVITY_NOT_FOUND');
    opened.add(url);
    return result;
  }
}

void main() {
  late _FakeLauncher launcher;

  setUp(() {
    UrlLauncherPlatform.instance = launcher = _FakeLauncher();
    PackageInfo.setMockInitialValues(
      appName: Brand.appName,
      packageName: 'de.georgidevelopment.uheft',
      version: '1.0.1',
      buildNumber: '25',
      buildSignature: '',
    );
  });

  Future<void> tapTile(WidgetTester tester, String title) async {
    await tester.scrollUntilVisible(find.text(title), 200);
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
    await tester.pumpAndSettle();
  }

  Future<void> pump(WidgetTester tester) =>
      tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), home: const AboutScreen()));

  testWidgets('Links öffnen die richtige Adresse', (tester) async {
    await pump(tester);
    const links = {
      'E-Mail schreiben': 'mailto:${Brand.supportEmail}',
      'Projektseite': Brand.websiteUrl,
      'Datenschutz': Brand.privacyUrl,
      'Impressum': Brand.imprintUrl,
      'Quellcode (GPL-3.0)': Brand.sourceUrl,
    };
    for (final title in links.keys) {
      await tapTile(tester, title);
    }
    expect(launcher.opened, links.values);
  });

  testWidgets('Bewerten öffnet den Store der Plattform', (tester) async {
    await pump(tester);
    await tapTile(tester, 'U-Heft bewerten');
    expect(launcher.opened, [
      if (defaultTargetPlatform == TargetPlatform.iOS) Brand.appStoreReviewUrl else Brand.playStoreUrl,
    ]);
  }, variant: const TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('Hinweis, wenn sich nichts öffnen lässt', (tester) async {
    await pump(tester);
    launcher.result = false;
    await tapTile(tester, 'Projektseite');
    expect(find.text('Keine passende App zum Öffnen gefunden.'), findsOneWidget);
  });

  testWidgets('Hinweis auch, wenn die Plattform einen Fehler meldet', (tester) async {
    await pump(tester);
    launcher.fails = true;
    await tapTile(tester, 'E-Mail schreiben');
    expect(find.text('Keine passende App zum Öffnen gefunden.'), findsOneWidget);
  });
}
