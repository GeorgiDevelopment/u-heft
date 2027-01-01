import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Über die App')),
      body: ListView(
        padding: listPadding(context),
        children: [
          Center(
            child: Column(
              children: [
                const AppLogo(),
                const SizedBox(height: 12),
                Text(Brand.appName, style: t.textTheme.headlineSmall),
                Text(Brand.madeBy, style: t.textTheme.bodyMedium),
                FutureBuilder(
                  future: PackageInfo.fromPlatform(),
                  builder: (context, s) => Text(
                    s.hasData ? 'Version ${s.data!.version} (${s.data!.buildNumber})' : '',
                    style: t.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(Brand.disclaimer, style: t.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Text(
            'Aufbau und Zeiträume orientieren sich am Kinderuntersuchungsheft des Gemeinsamen Bundesausschusses '
            '(Stand Juni 2026). Die App ist kein offizielles Angebot des G-BA oder einer Krankenkasse.',
            style: t.muted,
          ),
          const SectionTitle('So schützt die App eure Daten'),
          for (final (icon, text) in const [
            (
              Icons.phone_iphone_rounded,
              'Alle Daten liegen auf diesem Gerät, ohne Konto. Sicherungen landen nur in dem Ordner, den du wählst, und '
                  'sind mit deinem Wiederherstellungscode verschlüsselt.',
            ),
            (
              Icons.family_restroom_rounded,
              'Mit dem Familien-Sync gehen Daten nur verschlüsselt direkt zum gekoppelten Handy im selben WLAN – '
                  'ohne Server, ohne Konto.',
            ),
            (
              Icons.enhanced_encryption_outlined,
              'Datenbank und Heftfotos sind verschlüsselt. Der Schlüssel liegt im geschützten Speicher des Geräts.',
            ),
            (Icons.text_snippet_outlined, 'Die Texterkennung beim Scannen läuft vollständig auf dem Gerät.'),
            (Icons.photo_library_outlined, 'Scans landen nicht in deiner Fotomediathek.'),
            (Icons.block_rounded, 'Keine Werbung, keine Analyse, keine Weitergabe.'),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon, color: t.colorScheme.primary),
              title: Text(text),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.menu_book_rounded, color: t.colorScheme.primary),
            title: const Text('Das gelbe Papierheft bleibt das Original – bewahre es gut auf.'),
          ),
          const SectionTitle('Kontakt'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.person_outline_rounded),
                  title: Text(Brand.publisher),
                  subtitle: Text('Privates, nicht gewerbliches Projekt'),
                ),
                _LinkTile(
                  icon: Icons.mail_outline_rounded,
                  title: 'E-Mail schreiben',
                  label: Brand.supportEmail,
                  uri: Uri(scheme: 'mailto', path: Brand.supportEmail),
                ),
                _LinkTile(icon: Icons.public_rounded, title: 'Projektseite', uri: Uri.parse(Brand.websiteUrl)),
                _LinkTile(icon: Icons.privacy_tip_outlined, title: 'Datenschutz', uri: Uri.parse(Brand.privacyUrl)),
                _LinkTile(icon: Icons.gavel_rounded, title: 'Impressum', uri: Uri.parse(Brand.imprintUrl)),
                _LinkTile(icon: Icons.code_rounded, title: 'Quellcode (GPL-3.0)', uri: Uri.parse(Brand.sourceUrl)),
                _LinkTile(
                  icon: Icons.star_outline_rounded,
                  title: 'U-Heft bewerten',
                  label: _isIOS ? 'Im App Store' : 'Bei Google Play',
                  uri: Uri.parse(_isIOS ? Brand.appStoreReviewUrl : Brand.playStoreUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.article_outlined),
                  title: const Text('Open-Source-Lizenzen'),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: Brand.appName,
                    applicationLegalese: '${Brand.copyright}\n${Brand.madeBy}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(Brand.copyright, textAlign: TextAlign.center, style: t.muted),
        ],
      ),
    );
  }
}

bool get _isIOS => defaultTargetPlatform == TargetPlatform.iOS;

/// Öffnet [uri] außerhalb der App (Browser, Mail oder Store). U-Heft selbst lädt nichts aus dem Internet.
class _LinkTile extends StatelessWidget {
  const new({required this.icon, required this.title, required this.uri, this.label});

  final IconData icon;
  final String title;
  final Uri uri;

  /// Zweite Zeile; ohne Angabe die Adresse.
  final String? label;

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      // Keine passende App – Hinweis unten.
    }
    if (!opened && context.mounted) showSnack(context, 'Keine passende App zum Öffnen gefunden.');
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(label ?? '$uri'),
    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
    onTap: () => _open(context),
  );
}
