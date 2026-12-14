import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:uheft/core/brand/brand.dart';
import 'package:uheft/core/theme/app_theme.dart';
import 'package:uheft/core/widgets/common.dart';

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
                const ListTile(leading: Icon(Icons.mail_outline_rounded), title: Text(Brand.supportEmail)),
                const ListTile(
                  leading: Icon(Icons.public_rounded),
                  title: Text('Projektseite'),
                  subtitle: Text(Brand.websiteUrl),
                ),
                const ListTile(
                  leading: Icon(Icons.privacy_tip_outlined),
                  title: Text('Datenschutz'),
                  subtitle: Text(Brand.privacyUrl),
                ),
                const ListTile(
                  leading: Icon(Icons.gavel_rounded),
                  title: Text('Impressum'),
                  subtitle: Text(Brand.imprintUrl),
                ),
                const ListTile(
                  leading: Icon(Icons.code_rounded),
                  title: Text('Quellcode (GPL-3.0)'),
                  subtitle: Text(Brand.sourceUrl),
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
