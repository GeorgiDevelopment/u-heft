import 'package:material_ui/material_ui.dart';

/// Zentrale Angaben zur App. U-Heft ist ein privates, nicht gewerbliches Open-Source-Projekt.
abstract final class Brand {
  static const appName = 'U-Heft';
  static const publisher = 'Julius Georgi';
  static const tagline = 'Das gelbe Heft – übersichtlich und verschlüsselt auf deinem Handy.';
  static const madeBy = 'ein privates Projekt von $publisher';
  static const exportFooter = 'Erstellt mit $appName';
  static const copyright = '© 2026 $publisher';

  // Projektseite auf GitHub Pages (Quelle: site/, bauen mit `python3 site/build.py`). Ausgeschrieben, weil
  // tool/store_metadata.dart die Datenschutz-URL als Text aus dieser Datei liest.
  static const supportEmail = 'developer@georgi-development.de';
  static const websiteUrl = 'https://georgidevelopment.github.io/u-heft/';
  static const privacyUrl = 'https://georgidevelopment.github.io/u-heft/datenschutz/';
  static const imprintUrl = 'https://georgidevelopment.github.io/u-heft/impressum/';
  static const sourceUrl = 'https://github.com/GeorgiDevelopment/u-heft';

  /// Store-Einträge zum Bewerten (App Store: öffnet direkt das Bewertungsformular).
  static const appStoreReviewUrl = 'https://apps.apple.com/de/app/id6831211552?action=write-review';
  static const playStoreUrl = 'https://play.google.com/store/apps/details?id=de.georgidevelopment.uheft';

  /// Warmes Gelb des Papierhefts.
  static const heftYellow = Color(0xFFF2C230);

  /// Dunkelblauer Akzent (Logo, Schrift auf Gelb).
  static const accent = Color(0xFF1F3A5F);

  static const disclaimer =
      'Diese App ist eine persönliche Kopie deines Kinderuntersuchungshefts. '
      'Sie stellt keine Diagnosen und ersetzt nicht das Gespräch mit deiner '
      'Kinderärztin oder deinem Kinderarzt.';
}
