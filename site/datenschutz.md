# Datenschutzerklärung – U-Heft

> Quelle der Datenschutzerklärung auf der Projektseite (GitHub Pages). `python3 site/build.py` übernimmt diese Datei
> nach `site/datenschutz/index.html` (privates Projekt).

Stand: Dezember 2026

## Verantwortlicher

Julius Georgi (privat, nicht gewerblich), Zerzabelshofstr. 53, 90480 Nürnberg, E-Mail: developer@georgi-development.de

## Kurzfassung

U-Heft speichert alle Angaben auf deinem Gerät. Es gibt kein Benutzerkonto, keine Werbung und keine Analyse- oder
Tracking-Dienste. Sicherungen landen nur dort, wo du sie hinlegst, und sind mit deinem Wiederherstellungscode
verschlüsselt. Es gibt keinen Server: Mit dem optionalen **Familien-Sync** gehen Daten nur verschlüsselt direkt zu einem
gekoppelten Handy im selben WLAN. Ich erhalte keine Daten von dir oder deinem Kind.

## Welche Daten die App verarbeitet

Du kannst in der App folgende Angaben zu deinem Kind erfassen: Vorname, optional Nachname, Geburtsdatum, Geschlecht,
Angaben zur Geburt, Ergebnisse der Früherkennungsuntersuchungen aus dem Kinderuntersuchungsheft (U1–U9, Z1–Z6,
Screenings), Körpermaße, Notizen, Beobachtungen zur Stuhlfarbe, Zahndurchbruch, Impfungen aus dem Impfausweis
(Datum, Impfstoff, Chargennummer, Praxis – nur wenn die Funktion „Impfungen“ eingeschaltet ist) sowie Fotos von
Heftseiten. Dabei
handelt es sich um Gesundheitsdaten (Art. 9 DSGVO).

Diese Daten werden **nur auf deinem Gerät** gespeichert – mit Familien-Sync zusätzlich auf den gekoppelten Handys
(siehe unten):

- Die Datenbank ist verschlüsselt (SQLite3MultipleCiphers). Der Schlüssel liegt im geschützten Speicher des Geräts
  (Android Keystore bzw. iOS-Schlüsselbund) und verlässt das Gerät nicht.
- Fotos von Heftseiten werden verschlüsselt (AES-256-GCM) im privaten App-Speicher abgelegt und nicht in deiner
  Fotomediathek gespeichert.
- Die Texterkennung beim Scannen läuft vollständig auf dem Gerät.
- Die Daten der App gehen weder in System-Backups (Google-Konto, iCloud-Backup, Computer-Backup) noch in die
  Übertragung beim Gerätewechsel. Der Schlüssel bleibt auf dem Gerät; zum Umziehen dient die eigene, verschlüsselte
  Sicherung (unten).
- Ist die App-Sperre eingeschaltet, zeigt der App-Umschalter keine Vorschau der App. Bildschirmfotos sind möglich,
  solange die App entsperrt ist (unter Android 12 und älter bleiben sie bei eingeschalteter Sperre gesperrt). Die
  App-Sperre schützt vor neugierigen Blicken auf das entsperrte Gerät; die Verschlüsselung der
  Daten hängt nicht von ihr ab.
- Unverschlüsselte Zwischendateien (aufgenommene Fotos, geteilte PDFs) löscht die App nach der Verwendung. Bleibt nach
  einem Abbruch etwas liegen, entfernt die App geteilte PDFs beim nächsten Start und Fotos beim ersten Start nach
  einem Tag (so übersteht ein laufender Scan einen Neustart der App). Diese Dateien liegen im privaten
  Zwischenspeicher der App und gehen in kein Backup.

## Sicherung

Du kannst eine Sicherung einrichten. Dafür erzeugt die App einen zufälligen **Wiederherstellungscode**, den du
notierst oder ausdruckst. Die Sicherungsdatei enthält alle Daten der App einschließlich der Heftfotos und ist
vollständig mit diesem Code verschlüsselt (AES-256-GCM); ohne den Code ist sie nicht lesbar – auch nicht für mich.

- **Automatische Sicherung:** Die App schreibt die Datei in einen Ordner, den du auswählst (z. B. iCloud Drive,
  Nextcloud oder den Gerätespeicher) – nach Änderungen beim Verlassen und Öffnen der App. Es bleiben die drei
  neuesten Sicherungen und je die letzte der beiden Wochen davor.
  Liegt der Ordner bei einem Cloud-Anbieter, lädt dessen App die (verschlüsselte) Datei hoch; dafür gelten die
  Bedingungen dieses Anbieters. U-Heft selbst überträgt nichts.
- **Sicherung teilen:** Du kannst die Datei auch selbst weitergeben, z. B. per Dateien-App oder Nachricht.
- Der Wiederherstellungscode wird zusätzlich im geschützten Speicher des Geräts abgelegt, damit automatische
  Sicherungen ohne Eingabe möglich sind.
- **Ohne Wiederherstellungscode:** Auf ausdrücklichen Wunsch (Warnhinweis mit Bestätigung) sichert die App auch
  ohne Code. Die Datei ist dann **nicht geschützt**: Wer sie hat, kann mit der U-Heft-App alle Daten lesen. Ein
  später eingerichteter Code gilt für alle neuen Sicherungen.
- **Wiederherstellen** ersetzt alle Daten auf dem Gerät durch die der Sicherung.

## Familien-Sync (optional)

Mit dem Familien-Sync arbeiten mehrere Handys (z. B. beider Eltern) am selben U-Heft. Er ist aus, bis du in den
Einstellungen ein zweites Handy koppelst: Ein Handy zeigt einen QR-Code, das andere scannt ihn. Ein Konto, eine
E-Mail-Adresse oder eine Telefonnummer brauchst du nicht, und **es gibt keinen Server** – auch ich erhalte keine Daten.

- **Direkt von Handy zu Handy:** Die gekoppelten Handys gleichen sich ab, sobald beide im selben WLAN sind (oder eins den
  Hotspot des anderen nutzt) und U-Heft auf beiden Handys geöffnet ist – im Hintergrund wird nicht abgeglichen.
  Verbindungen baut die App nur zu Adressen im lokalen Netz auf.
- **Verschlüsselt:** Jede Verbindung ist mit dem Noise-Protokoll verschlüsselt und auf die gekoppelten Handys
  beschränkt. Andere Geräte im WLAN können nichts mitlesen oder einschleusen. Sie sehen nur, dass dort ein U-Heft läuft
  (eine zufällige Kennung), und wann zwei Handys sich abgleichen.
- **Gerätesuche:** Damit sich die Handys finden, macht sich die App im lokalen Netz sichtbar (Bonjour bzw. Android NSD,
  Teil des Betriebssystems). Unter iOS fragt das System einmal nach „Lokales Netzwerk“.
- **Entfernen:** Entfernst du ein Handy, bekommt es keine neuen Daten mehr. Was schon darauf ist, bleibt dort.

Rechtsgrundlage: Die Übertragung erfolgt ausschließlich zwischen deinen bzw. euren Geräten und unter eurer Kontrolle.
Eine Übermittlung an mich oder Dritte findet nicht statt.

## Erinnerungen

Schaltest du Erinnerungen ein, plant die App lokale Mitteilungen des Betriebssystems (Beginn des empfohlenen
Zeitraums einer Untersuchung, Vorabend eines eingetragenen Termins, Impfungen laut Impfkalender). Titel und Text der
geplanten Mitteilungen speichert das Betriebssystem bzw. die App bis zur Anzeige unverschlüsselt im privaten
App-Speicher. Ist die App-Sperre eingeschaltet, enthalten Mitteilungen weder Namen noch Untersuchung („Neue
Erinnerung im U-Heft“). Auf dem gesperrten Bildschirm zeigt Android den Text nur, wenn du das in den
Systemeinstellungen erlaubst. Es wird nichts über das Internet verschickt.

Rechtsgrundlage: Die Verarbeitung erfolgt ausschließlich auf deinem Gerät und unter deiner Kontrolle. Eine
Übermittlung an mich oder Dritte findet nicht statt.

## Berechtigungen

- **Kamera bzw. Fotos:** nur wenn du eine Heftseite scannst oder auswählst.
- **Biometrie (Fingerabdruck, Gesichtserkennung, Gerätecode):** nur wenn du die App-Sperre aktivierst. Die
  biometrischen Daten verarbeitet ausschließlich das Betriebssystem.
- **Kalender:** nur wenn du einen Termin aktiv in deinen Kalender übernimmst (über die Kalender-App des Systems).
  Der Eintrag enthält den Vornamen deines Kindes und die Untersuchung bzw. Impfung. Er liegt dann in deinem
  Kalender – synchronisiert dieser mit einem Konto (z. B. iCloud oder Google), gelten dessen Bedingungen.
- **Mitteilungen:** nur wenn du Erinnerungen einschaltest. Unter Android zusätzlich „Nach dem Neustart ausführen“,
  damit geplante Erinnerungen einen Neustart des Geräts überstehen.
- **Ordnerzugriff:** nur auf den Ordner, den du für Sicherungen auswählst.
- **Netzwerk (Android: „Internet“, iOS: „Lokales Netzwerk“):** nur für den Familien-Sync im lokalen Netz. Ohne
  gekoppeltes Handy baut die App keine Verbindung auf; ins Internet verbindet sie sich nie.

## Weitergabe durch dich

Wenn du eine Teilnahmekarte oder eine Heft-Zusammenfassung als PDF teilst, entscheidest du selbst, an wen. Die
Teilnahmekarte enthält bewusst keine Untersuchungsergebnisse. Nur wenn du „Masernschutz auf der Teilnahmekarte“
ausdrücklich einschaltest, stehen dort zusätzlich die von dir eingetragenen Daten der Masern-Impfungen.

## Speicherdauer und Löschung

Die Daten bleiben gespeichert, bis du sie in der App löschst oder die App deinstallierst. Was du löschst, entfernt
die App endgültig; frühere Fassungen geänderter Einträge bewahrt sie nicht auf. Entfernst du ein Kind, werden alle
zugehörigen Einträge und Heftfotos gelöscht. Mit der Deinstallation werden alle Daten unwiderruflich entfernt,
unter Android auch die Schlüssel. Unter iOS bleiben Einträge im Schlüsselbund nach dem Löschen einer App erhalten
(Verhalten des Betriebssystems): Schlüssel und Wiederherstellungscode liegen weiter verschlüsselt auf dem Gerät,
sind nur für U-Heft lesbar und werden bei einer erneuten Installation wiederverwendet. Die Kopplung mit dem anderen
Handy löscht die App beim ersten Start nach einer erneuten Installation. Mit Familien-Sync löschen sich
Einträge beim nächsten Abgleich auch auf den gekoppelten Handys. Sicherungsdateien in deinem Ordner bleiben erhalten,
bis du sie selbst löschst oder die
automatische Sicherung sie aussortiert – Sicherungen von vor dem Löschen enthalten die gelöschten Daten noch.

## Vertrieb über App-Stores

U-Heft ist kostenlos. Beim Herunterladen über Google Play bzw. den App Store verarbeiten Google bzw. Apple Daten in
eigener Verantwortung (z. B. Kontodaten, Absturzberichte des Betriebssystems, sofern du diese erlaubt hast). Ich
erhalte dabei keine Daten aus der App, nur zusammengefasste Statistiken der Stores (z. B. Anzahl der Installationen).
Die App enthält keine Kauf- oder Bezahlfunktion. Es gelten die Datenschutzbestimmungen von Google bzw. Apple.

## Diese Website

Die Projektseite liegt bei GitHub Pages (GitHub, Inc., 88 Colin P. Kelly Jr. Street, San Francisco, CA 94107, USA).
Beim Aufruf verarbeitet GitHub technisch nötige Daten wie deine IP-Adresse, Datum und Uhrzeit und die aufgerufene
Seite, um die Seite auszuliefern und gegen Angriffe zu schützen. Dabei können Daten in die USA übertragen werden;
GitHub ist nach dem EU-US Data Privacy Framework zertifiziert, für das ein Angemessenheitsbeschluss der EU-Kommission
besteht (Art. 45 DSGVO). Rechtsgrundlage ist mein berechtigtes Interesse an einer sicheren
Bereitstellung der Seite (Art. 6 Abs. 1 lit. f DSGVO). Näheres in der
[Datenschutzerklärung von GitHub](https://docs.github.com/de/site-policy/privacy-policies/github-general-privacy-statement).
Die Seite setzt keine Cookies, lädt keine Schriften oder Skripte von Dritten und nutzt keine Analyse.

## Testversionen

- **Android:** Am geschlossenen Test bei Google Play nimmst du teil, indem du selbst der Gruppe „U-Heft Tester“ bei
  Google Groups beitrittst. Als Inhaber der Gruppe sehe ich dabei die Adresse deines Google-Kontos; andere Mitglieder
  sehen sie nicht. Google Play stellt mir außerdem Angaben zum Test bereit, etwa Installationen, Absturzberichte und
  Rückmeldungen. Anbieter ist Google Ireland Limited, Gordon House, Barrow Street, Dublin 4, Irland.
- **iPhone:** Den Test öffnest du über einen öffentlichen Link in TestFlight, der App von Apple für Testversionen.
  Apple stellt mir dann Angaben zum Test bereit, etwa Installationen, Gerätemodell, Systemversion, Absturzberichte und
  Rückmeldungen, die du über TestFlight schickst, je nach deinen Einstellungen bei Apple auch Name und E-Mail-Adresse.
  Anbieter ist Apple Distribution International Ltd., Hollyhill Industrial Estate, Hollyhill, Cork, Irland.

Rechtsgrundlage ist Art. 6 Abs. 1 lit. b DSGVO (Teilnahme am Test auf deinen Wunsch). Wer sich früher über das
Formular auf georgi-development.de angemeldet hat, steht mit seiner damaligen Einwilligung weiter in der Gruppe bzw. in
TestFlight (Art. 6 Abs. 1 lit. a DSGVO). Du kannst die Gruppe jederzeit verlassen oder den Test in TestFlight beenden;
eine E-Mail an developer@georgi-development.de genügt, und ich entferne dich sofort. Endet der Test, lösche ich die
Gruppe und entferne die Tester.

## Spenden

Wer das Projekt unterstützen möchte, kann freiwillig über [Ko-fi](https://ko-fi.com/uheft) spenden. Die App selbst
enthält keinen Spendenaufruf und keine Bezahlfunktion, und Spenden bringen keine Vorteile. Ko-fi (Ko-fi Labs Limited,
Vereinigtes Königreich) stellt die Spendenseite bereit; die Zahlung läuft über PayPal (PayPal (Europe) S.à r.l. et
Cie, S.C.A., 22–24 Boulevard Royal, L-2449 Luxemburg). Beide verarbeiten deine Angaben in eigener Verantwortung. Ich
sehe dabei den Betrag, den Namen, den du bei Ko-fi angibst, und eine Nachricht, falls du eine schreibst; über PayPal
können mir außerdem dein Name und deine E-Mail-Adresse übermittelt werden. Ich nutze diese Angaben nur, um die Spende zuzuordnen, und gebe sie nicht weiter (Art. 6 Abs. 1 lit. b DSGVO).

## Deine Rechte

Aus der App selbst erhalte ich keine personenbezogenen Daten – sie liegen nur bei dir, und du kannst sie in der App
jederzeit ändern oder löschen. Für die Daten, die ich doch verarbeite (Testgruppe, TestFlight, Anfragen per E-Mail),
hast du nach der DSGVO das Recht auf

- **Auskunft** (Art. 15), **Berichtigung** (Art. 16), **Löschung** (Art. 17) und **Einschränkung der Verarbeitung**
  (Art. 18),
- **Datenübertragbarkeit** (Art. 20),
- **Widerspruch** gegen Verarbeitungen auf Grundlage berechtigter Interessen (Art. 21),
- **Widerruf** einer Einwilligung mit Wirkung für die Zukunft (Art. 7 Abs. 3); die Verarbeitung bis zum Widerruf
  bleibt rechtmäßig.

Eine formlose E-Mail an developer@georgi-development.de genügt. Außerdem kannst du dich bei einer
Datenschutz-Aufsichtsbehörde beschweren (Art. 77), etwa bei der für mich zuständigen: Bayerisches Landesamt für
Datenschutzaufsicht, Promenade 18, 91522 Ansbach, [www.lda.bayern.de](https://www.lda.bayern.de).
