# U-Heft – das gelbe Kinderuntersuchungsheft, digital

Ein privates, nicht kommerzielles Open-Source-Projekt von Julius Georgi – kostenlos, ohne Werbung, ohne Konto und
ohne Server. Projektseite: [georgidevelopment.github.io/u-heft](https://georgidevelopment.github.io/u-heft/)

Eltern-App (Android und iOS) für das gelbe Kinderuntersuchungsheft des G-BA: U- und Zahnarzt-Untersuchungen mit
Zeitfenstern und Erinnerungen, Ergebnisse, Impfungen nach dem STIKO-Kalender, Wachstumsverlauf und verschlüsselte Fotos
der Heftseiten. Die Texterkennung läuft vollständig auf dem Gerät.

> Kein Medizinprodukt, keine Diagnosen. Das Papierheft bleibt das Original.

<p>
  <img src="site/src/img/screen-1.jpg" width="200" alt="Übersicht mit der nächsten Untersuchung">
  <img src="site/src/img/screen-2.jpg" width="200" alt="Alle U- und Zahnarzttermine, berechnet aus dem Geburtsdatum">
  <img src="site/src/img/screen-4.jpg" width="200" alt="Heftseite abfotografieren – Werte werden erkannt">
  <img src="site/src/img/screen-5.jpg" width="200" alt="Wachstum: Verlauf der Messwerte als Kurve">
</p>

<sub>Screenshots mit Beispieldaten. Weitere auf der [Projektseite](https://georgidevelopment.github.io/u-heft/).</sub>

## Datenschutz

- Alle Daten bleiben verschlüsselt auf dem Handy (SQLite3MultipleCiphers, Schlüssel im Keychain bzw. Keystore).
- Keine Cloud, keine Google-Dienste, keine Telemetrie. Netzwerk nur für den Familien-Sync direkt zwischen gekoppelten
  Handys im lokalen Netz.
- Sicherungen verschlüsselt mit deinem Wiederherstellungscode, in einen Ordner deiner Wahl.

Datenschutzerklärung: [georgidevelopment.github.io/u-heft/datenschutz](https://georgidevelopment.github.io/u-heft/datenschutz/)

## Bauen

```bash
cd app && flutter pub get && flutter test
```

```bash
cd app && flutter run
```

Voraussetzungen: Flutter 3.50 / Dart 3.13, Xcode 26 (iOS 15.5+), Android SDK (minSdk 24).

## Fehler und Ideen

Fehler und Ideen gern als [Issue](https://github.com/GeorgiDevelopment/u-heft/issues) – bitte ohne Fotos des Hefts,
Namen oder Messwerte. Änderungen kannst du als Pull Request vorschlagen; was übernommen wird, entscheide ich. Die
Bedingungen für Beiträge stehen in der Vorlage, die beim Pull Request erscheint. Sicherheitslücken bitte vertraulich
melden: [SECURITY.md](.github/SECURITY.md).

## Unterstützen

Wenn du das Projekt unterstützen möchtest: [ko-fi.com/uheft](https://ko-fi.com/uheft). Spenden sind freiwillig und
ohne Gegenleistung, alle Funktionen bleiben für alle kostenlos.

## In English

U-Heft is a free, open-source Flutter app (Android and iOS) for German parents: a digital, encrypted copy of the
yellow child health booklet (*Kinderuntersuchungsheft*). It works fully offline – no account, no server, no tracking.
The app is in German. Bug reports are welcome as issues; pull requests are welcome as suggestions.

## Lizenz

© 2026 Julius Georgi. U-Heft ist freie Software unter der **GNU General Public License v3.0 oder später**
(`GPL-3.0-or-later`, siehe [LICENSE](LICENSE)). Fremde Bestandteile: [NOTICE](NOTICE).
Kein Medizinprodukt; keine Gewährleistung im Rahmen der Lizenz.
