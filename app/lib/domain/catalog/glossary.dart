/// Laienverständliche Erklärungen für Fachbegriffe aus dem Kinderuntersuchungsheft.
///
/// Die Schlüssel werden in `form_catalog.dart` über `FormItem.glossaryKey`
/// referenziert.
library;

class GlossaryEntry {
  const new(this.term, this.explanation);

  final String term;
  final String explanation;
}

const Map<String, GlossaryEntry> glossary = {
  'aabr': GlossaryEntry(
    'AABR',
    'Automatisierte Hirnstamm-Audiometrie: Über kleine Klebeelektroden wird gemessen, ob das Gehirn auf leise Klickgeräusche im Ohr reagiert. Der Test ist schmerzlos und läuft meist im Schlaf.',
  ),
  'abusus': GlossaryEntry(
    'Abusus',
    'Missbrauch von Suchtmitteln wie Alkohol, Nikotin, Medikamenten oder Drogen während der Schwangerschaft.',
  ),
  'adipositaspraevention': GlossaryEntry(
    'Adipositasprävention',
    'Vorbeugung von starkem Übergewicht, zum Beispiel durch ausgewogene Ernährung und viel Bewegung im Alltag.',
  ),
  'aetiologie': GlossaryEntry(
    'Ätiologie',
    'Die Ursachen einer Erkrankung. Hier geht es darum, wie Karies und andere Erkrankungen im Mund entstehen.',
  ),
  'alpha_beta_winkel': GlossaryEntry(
    'Alpha- und Beta-Winkel',
    'Winkel, die im Ultraschallbild der Hüfte gemessen werden. Sie zeigen, wie gut die Hüftpfanne den Hüftkopf überdacht.',
  ),
  'antikoerper_suchtest': GlossaryEntry(
    'Antikörper-Suchtest',
    'Bluttest in der Schwangerschaft, der nach Antikörpern sucht, die sich gegen die Blutkörperchen des Babys richten könnten. Bei positivem Ergebnis wird das Baby nach der Geburt besonders aufmerksam beobachtet.',
  ),
  'apgar': GlossaryEntry(
    'Apgar-Wert',
    'Punktwert, mit dem kurz nach der Geburt Atmung, Herzschlag, Muskelspannung, Reflexe und Hautfarbe beurteilt werden. Je Bereich gibt es 0 bis 2 Punkte, insgesamt also höchstens 10.',
  ),
  'augen_morphologie': GlossaryEntry(
    'Morphologische Auffälligkeiten der Augen',
    'Sichtbare Besonderheiten im Aufbau der Augen, etwa ein hängendes Oberlid (Ptosis), eine weißlich schimmernde Pupille (Leukokorie), auffällig große oder kleine Augäpfel oder eine Spaltbildung der Regenbogenhaut (Kolobom).',
  ),
  'auskultation': GlossaryEntry(
    'Auskultation',
    'Abhören des Körpers mit dem Stethoskop, zum Beispiel von Lunge und Herz.',
  ),
  'b_streptokokken': GlossaryEntry(
    'B-Streptokokken',
    'Bakterien, die bei vielen gesunden Frauen in der Scheide vorkommen. Da sie bei der Geburt auf das Baby übergehen können, wird bei positivem Befund oft vorbeugend ein Antibiotikum gegeben.',
  ),
  'base_excess': GlossaryEntry(
    'Base excess',
    'Laborwert aus dem Nabelschnurblut, der zusammen mit dem pH-Wert zeigt, ob das Baby während der Geburt gut mit Sauerstoff versorgt war.',
  ),
  'beckenendlage': GlossaryEntry(
    'Beckenendlage',
    'Das Baby liegt vor der Geburt mit dem Po oder den Füßen nach unten statt mit dem Kopf. Das gilt als Risikofaktor für eine Fehlentwicklung der Hüfte.',
  ),
  'brueckner_test': GlossaryEntry(
    'Brückner-Test',
    'Die Ärztin oder der Arzt leuchtet aus etwas Abstand mit einem Augenspiegel in beide Augen und vergleicht den roten Lichtreflex der Pupillen. Unterschiede können auf Schielen, Trübungen oder unterschiedliche Sehstärken hinweisen.',
  ),
  'crepitatio_capitis': GlossaryEntry(
    'Crepitatio capitis',
    'Knistern oder Reiben beim Abtasten des Schädels, das zum Beispiel auf einen Knochenbruch hinweisen kann.',
  ),
  'durchfallendes_licht': GlossaryEntry(
    'Prüfung im durchfallenden Licht',
    'Die Augen werden mit einer Lampe durchleuchtet. Erscheint der Lichtreflex nicht gleichmäßig rot, kann zum Beispiel eine Trübung der Linse vorliegen.',
  ),
  'dysgnathie': GlossaryEntry(
    'Dysgnathie',
    'Fehlstellung der Kiefer oder Zähne zueinander, zum Beispiel ein offener Biss oder ein Kreuzbiss.',
  ),
  'dysmorphie': GlossaryEntry(
    'Dysmorphiezeichen',
    'Kleine Besonderheiten im Körperbau oder in der Gesichtsform. Sie sind oft harmlos, können aber manchmal ein Hinweis auf eine angeborene Erkrankung sein.',
  ),
  'einziehungen': GlossaryEntry(
    'Einziehungen',
    'Beim Einatmen sinkt die Haut zwischen den Rippen oder unter dem Brustbein ein. Das kann ein Zeichen für erschwertes Atmen sein.',
  ),
  'femoralispulse': GlossaryEntry(
    'Femoralispulse',
    'Pulsschlag in der Leiste. Ist er schwach oder nicht tastbar, kann das auf eine Verengung der Hauptschlagader hinweisen.',
  ),
  'fixationsschwaeche': GlossaryEntry(
    'Fixationsschwäche',
    'Das Kind kann einen Gegenstand mit einem Auge nicht richtig anschauen oder ihm nicht mit dem Blick folgen. Das kann auf eine Sehschwäche hinweisen.',
  ),
  'fluoridlack': GlossaryEntry(
    'Fluoridlack',
    'Lack mit hoch konzentriertem Fluorid, den die Zahnarztpraxis auf die Zähne aufträgt. Er härtet den Zahnschmelz und schützt so vor Karies.',
  ),
  'fluoridquellen': GlossaryEntry(
    'Andere Fluoridquellen',
    'Neben Zahnpasta und Tabletten kann Fluorid auch über fluoridiertes Speisesalz oder bestimmte Mineralwässer aufgenommen werden.',
  ),
  'fluoridtabletten': GlossaryEntry(
    'Fluoridtabletten',
    'Tabletten mit Fluorid zur Kariesvorbeugung, oft zusammen mit Vitamin D. Sie werden meist im ersten Lebensjahr gegeben, wenn noch keine fluoridhaltige Zahnpasta verwendet wird.',
  ),
  'fontanelle': GlossaryEntry(
    'Fontanelle',
    'Weiche Lücke zwischen den Schädelknochen des Babys, vor allem oben am Kopf, die sich in den ersten Lebensjahren schließt. Beim Fontanellentonus wird geprüft, ob sie zu gespannt oder eingesunken ist.',
  ),
  'frakturzeichen': GlossaryEntry(
    'Klinische Frakturzeichen',
    'Hinweise auf einen Knochenbruch, etwa eine Schwellung, Schmerzen bei Bewegung oder eine Schonhaltung.',
  ),
  'frontzahntrauma': GlossaryEntry(
    'Frontzahntrauma',
    'Verletzung der Schneidezähne, etwa durch einen Sturz – zum Beispiel ein abgebrochener, gelockerter oder verschobener Zahn.',
  ),
  'fruehe_hilfen': GlossaryEntry(
    'Frühe Hilfen',
    'Kostenlose Unterstützungsangebote für werdende Eltern und Familien mit kleinen Kindern, zum Beispiel Familienhebammen oder Beratungsstellen vor Ort.',
  ),
  'galant': GlossaryEntry(
    'Galant-Reflex',
    'Angeborener Reflex beim Neugeborenen: Streicht man seitlich neben der Wirbelsäule über den Rücken, krümmt das Baby den Rumpf zu dieser Seite.',
  ),
  'geburtsmodus': GlossaryEntry(
    'Geburtsmodus',
    'Art der Geburt: spontan (natürliche Geburt), Sectio (Kaiserschnitt) oder vaginale Operation mit Saugglocke (Vakuum) bzw. Geburtszange (Forceps).',
  ),
  'gestationsdiabetes': GlossaryEntry(
    'Gestationsdiabetes',
    'Schwangerschaftsdiabetes: erhöhter Blutzucker, der erstmals in der Schwangerschaft auftritt und meist nach der Geburt wieder verschwindet.',
  ),
  'gingivitis': GlossaryEntry(
    'Gingivitis',
    'Entzündung des Zahnfleischs, meist durch Zahnbelag. Das Zahnfleisch ist dann gerötet, geschwollen oder blutet leicht.',
  ),
  'greifreflex': GlossaryEntry(
    'Greifreflex',
    'Angeborener Reflex: Berührt man die Handfläche oder Fußsohle des Babys, schließen sich die Finger bzw. Zehen. Er verliert sich im Laufe der ersten Lebensmonate.',
  ),
  'gruppenprophylaxe': GlossaryEntry(
    'Gruppenprophylaxe',
    'Zahngesundheitsvorsorge in Kita oder Schule, etwa durch gemeinsame Zahnputzübungen oder das Auftragen von Fluoridlack.',
  ),
  'haemangiom': GlossaryEntry(
    'Hämangiom',
    'Blutschwämmchen: gutartige, meist rote Gefäßwucherung der Haut. Viele bilden sich von selbst zurück.',
  ),
  'hernie': GlossaryEntry(
    'Hernie',
    'Bruch, zum Beispiel Leisten- oder Nabelbruch: Gewebe wölbt sich durch eine Lücke in der Bauchwand nach außen.',
  ),
  'herznebengeraeusche': GlossaryEntry(
    'Herznebengeräusche',
    'Zusätzliche Geräusche beim Abhören des Herzens. Bei Kindern sind sie häufig harmlos, sie können aber auch auf einen Herzfehler hinweisen.',
  ),
  'hodenhochstand': GlossaryEntry(
    'Hodenhochstand',
    'Ein oder beide Hoden befinden sich nicht im Hodensack, sondern weiter oben in der Leiste oder im Bauch.',
  ),
  'hornhautreflexbildchen': GlossaryEntry(
    'Hornhautreflexbildchen',
    'Spiegelung einer Lichtquelle auf der Hornhaut beider Augen. Liegen die Lichtpunkte nicht an der gleichen Stelle, kann das Kind schielen.',
  ),
  'hueftdysplasie': GlossaryEntry(
    'Hüftdysplasie',
    'Fehlentwicklung des Hüftgelenks, bei der die Hüftpfanne den Hüftkopf nicht ausreichend umschließt. Früh erkannt, lässt sie sich meist gut behandeln.',
  ),
  'hueftsonographie': GlossaryEntry(
    'Hüftsonographie',
    'Schmerzfreie Ultraschalluntersuchung der Hüftgelenke, die zeigt, ob sich die Hüften richtig entwickeln.',
  ),
  'hueftyp_graf': GlossaryEntry(
    'Hüfttyp nach Graf',
    'Einteilung der Hüfte im Ultraschall. Typ I ist eine ausgereifte, gesunde Hüfte; Typ IIa kann in den ersten Lebenswochen noch normal sein, höhere Typen bedeuten eine zunehmende Reifungsstörung.',
  ),
  'hydramnion': GlossaryEntry('(Poly-)Hydramnion', 'Ungewöhnlich viel Fruchtwasser in der Schwangerschaft.'),
  'hydratation': GlossaryEntry(
    'Hydratationszustand',
    'Flüssigkeitshaushalt des Körpers. Geprüft wird, ob das Baby genug getrunken hat oder Zeichen von Flüssigkeitsmangel zeigt.',
  ),
  'hyperbilirubinaemie': GlossaryEntry(
    'Hyperbilirubinämie',
    'Erhöhter Wert des gelben Blutfarbstoffs Bilirubin, der zur Neugeborenengelbsucht führt. Ist sie ausgeprägt, wird sie zum Beispiel mit Licht (Fototherapie) behandelt.',
  ),
  'ikterus': GlossaryEntry(
    'Ikterus',
    'Gelbsucht: Gelbfärbung von Haut und Augen. Bei Neugeborenen tritt sie in den ersten Tagen häufig auf, ist meist harmlos und wird kontrolliert.',
  ),
  'immundefekt': GlossaryEntry(
    'Immundefekt',
    'Schwäche der körpereigenen Abwehr, durch die Infektionen häufiger oder schwerer verlaufen können.',
  ),
  'infantiles_schlucken': GlossaryEntry(
    'Infantiles Schlucken',
    'Babyhaftes Schluckmuster, bei dem die Zunge gegen oder zwischen die Zähne drückt. Es kann die Zahnstellung und das Sprechen beeinflussen.',
  ),
  'initiallaesion': GlossaryEntry(
    'Kariöse Initialläsion',
    'Frühstadium von Karies, meist als weißer, kreidiger Fleck auf dem Zahn zu sehen. In diesem Stadium kann sich der Zahnschmelz durch gute Pflege und Fluorid noch erholen.',
  ),
  'j1': GlossaryEntry(
    'J1 (Jugendgesundheitsuntersuchung)',
    'Kostenlose Untersuchung zwischen dem 13. und 14. Geburtstag (möglich ab 12 bis vor dem 15. Geburtstag). Sie steht nicht im gelben Heft; die Befunde bleiben in der Praxis.',
  ),
  'kariesprophylaxe': GlossaryEntry(
    'Kariesprophylaxe',
    'Vorbeugung gegen Karies, vor allem durch Zähneputzen mit fluoridhaltiger Zahnpasta, zahngesunde Ernährung und regelmäßige Kontrollen.',
  ),
  'kariesrisiko': GlossaryEntry(
    'Erhöhtes Kariesrisiko',
    'Die Zahnärztin oder der Zahnarzt schätzt ein, dass das Kind leichter Karies bekommen könnte, etwa wegen vorhandener Karies oder vieler süßer Zwischenmahlzeiten. Dann sind zusätzliche Vorsorgemaßnahmen sinnvoll.',
  ),
  'karioeser_defekt': GlossaryEntry(
    'Kariöser Defekt',
    'Ein „Loch im Zahn“: Die Karies hat den Zahnschmelz bereits durchbrochen und muss meist behandelt werden.',
  ),
  'kephalhaematom': GlossaryEntry(
    'Kephalhämatom',
    'Bluterguss zwischen Schädelknochen und Knochenhaut, der durch Druck bei der Geburt entstehen kann. Er bildet sich meist innerhalb einiger Wochen von selbst zurück.',
  ),
  'kiefer_gaumenanomalie': GlossaryEntry(
    'Kiefer-Gaumenanomalie',
    'Fehlbildung von Kiefer oder Gaumen, zum Beispiel eine Lippen-Kiefer-Gaumen-Spalte.',
  ),
  'kieferanomalie': GlossaryEntry(
    'Kieferanomalie',
    'Abweichung in Form, Größe oder Stellung der Kiefer, die das Zusammenbeißen der Zähne beeinflussen kann.',
  ),
  'kieferkamm': GlossaryEntry(
    'Kieferkamm',
    'Der zahnlose Kieferwulst des Babys, aus dem später die Zähne durchbrechen.',
  ),
  'kindslage': GlossaryEntry(
    'Kindslage',
    'Lage des Babys bei der Geburt: Schädellage (Kopf voran, am häufigsten), Beckenendlage (Po oder Füße voran) oder Querlage (quer im Bauch).',
  ),
  'konnatale_hoerstoerung': GlossaryEntry(
    'Konnatale Hörstörung',
    'Angeborene Hörstörung. Risikofaktoren sind zum Beispiel Hörstörungen in der Familie, bestimmte Infektionen in der Schwangerschaft oder eine sehr frühe Geburt.',
  ),
  'kopffehlhaltung': GlossaryEntry(
    'Kopffehlhaltung',
    'Das Kind hält den Kopf dauerhaft schief oder gedreht. Das kann zum Beispiel mit Schielen oder verspannten Halsmuskeln zusammenhängen.',
  ),
  'kritischer_herzfehler': GlossaryEntry(
    'Kritischer Herzfehler',
    'Angeborener Herzfehler, der bald nach der Geburt behandelt werden muss. Ist er schon vor der Geburt bekannt, wird das Pulsoxymetrie-Screening nicht benötigt.',
  ),
  'lagebedingte_schaedelasymmetrie': GlossaryEntry(
    'Lagebedingte Schädelasymmetrie',
    'Abflachung des Hinterkopfs, weil das Baby oft auf derselben Stelle liegt. Sie lässt sich meist durch wechselnde Lagerung gut beeinflussen.',
  ),
  'leber_milz': GlossaryEntry(
    'Leber- und Milzgröße',
    'Durch Abtasten des Bauches wird geprüft, ob Leber und Milz normal groß sind.',
  ),
  'mamillenabstand': GlossaryEntry(
    'Mamillenabstand',
    'Abstand der Brustwarzen zueinander. Ein auffällig großer Abstand kann ein Hinweis auf eine angeborene Besonderheit sein.',
  ),
  'mehrfachteststreifen': GlossaryEntry(
    'Mehrfachteststreifen',
    'Teststreifen, der kurz in den Urin getaucht wird und mehrere Werte gleichzeitig anzeigt, etwa Eiweiß, Zucker oder Blut.',
  ),
  'mih': GlossaryEntry(
    'Molaren-Inzisiven-Hypomineralisation',
    'Störung der Zahnschmelzbildung an bleibenden Backen- und Schneidezähnen („Kreidezähne“). Die Zähne zeigen weißlich-gelbe bis bräunliche Flecken und sind oft empfindlich.',
  ),
  'mmh': GlossaryEntry(
    'Milchmolaren-Hypomineralisation',
    'Störung der Zahnschmelzbildung an den Milchbackenzähnen („Kreidezähne“). Es zeigen sich weiß-gelbliche oder gelb-braune Flecken, und der Schmelz kann leicht abplatzen.',
  ),
  'moro': GlossaryEntry(
    'Moro-Reaktion',
    'Angeborener Schreckreflex: Bei einer plötzlichen Lageveränderung breitet das Baby die Arme aus und führt sie dann wieder zusammen. Er verschwindet nach einigen Monaten.',
  ),
  'mukoviszidose': GlossaryEntry(
    'Mukoviszidose',
    'Angeborene Erkrankung, bei der zäher Schleim vor allem Lunge und Verdauung beeinträchtigt. Wird sie früh erkannt, kann die Behandlung rechtzeitig beginnen.',
  ),
  'mundschluss': GlossaryEntry(
    'Fehlender Mundschluss',
    'Der Mund steht in Ruhe meist offen. Ursache kann zum Beispiel eine behinderte Nasenatmung oder eine schwache Mundmuskulatur sein.',
  ),
  'muskeleigenreflexe': GlossaryEntry(
    'Muskeleigenreflexe',
    'Reflexe wie der Kniesehnenreflex, die mit einem kleinen Hammer ausgelöst werden. Sie geben Hinweise darauf, wie Nerven und Muskeln zusammenarbeiten.',
  ),
  'muskeltonus': GlossaryEntry('Muskeltonus', 'Grundspannung der Muskeln. Sie kann zu schlaff oder zu stark sein.'),
  'naevi': GlossaryEntry(
    'Naevi',
    'Muttermale oder Leberflecken, also umschriebene Farbveränderungen der Haut. Meist sind sie harmlos.',
  ),
  'neugeborenen_screening': GlossaryEntry(
    'Erweitertes Neugeborenen-Screening',
    'Untersuchung weniger Blutstropfen auf seltene angeborene Stoffwechsel- und Hormonstörungen, die sich bei früher Erkennung gut behandeln lassen.',
  ),
  'neugeborenenreflexe': GlossaryEntry(
    'Neugeborenenreflexe',
    'Angeborene Reflexe wie Saug-, Greif- oder Moro-Reflex, die in den ersten Lebensmonaten nach und nach verschwinden.',
  ),
  'nuckelflasche': GlossaryEntry(
    'Nuckelflasche mit gesüßten Getränken',
    'Häufiges Nuckeln an Saft, gesüßtem Tee oder anderen süßen Getränken umspült die Zähne lange mit Zucker und kann früh zu Karies führen.',
  ),
  'nystagmus': GlossaryEntry('Nystagmus', 'Unwillkürliches, rhythmisches Zittern oder Hin- und Herbewegen der Augen.'),
  'obstipation': GlossaryEntry('Obstipation', 'Verstopfung: seltener, harter oder schmerzhafter Stuhlgang.'),
  'oedem': GlossaryEntry('Ödem', 'Schwellung durch eine Wasseransammlung im Gewebe.'),
  'ohrfehlbildung': GlossaryEntry(
    'Ohrfehlbildung',
    'Besonderheiten am äußeren Ohr, etwa kleine Gänge vor dem Ohr (Ohrfisteln), Hautanhängsel oder ein fehlender Gehörgang (Atresie).',
  ),
  'oligohydramnion': GlossaryEntry('Oligohydramnion', 'Ungewöhnlich wenig Fruchtwasser in der Schwangerschaft.'),
  'opisthotonus': GlossaryEntry(
    'Opisthotonus',
    'Starke Überstreckung von Kopf und Rücken nach hinten. Tritt sie dauerhaft auf, wird sie genauer abgeklärt.',
  ),
  'orofacialer_hypotonus': GlossaryEntry(
    'Orofazialer Hypotonus',
    'Schwache Muskelspannung im Mund- und Gesichtsbereich, erkennbar zum Beispiel an einem offenen Mund oder einer vorgeschobenen Zunge.',
  ),
  'paedaudiologie': GlossaryEntry(
    'Pädaudiologische Diagnostik',
    'Genaue Hörprüfung bei Fachleuten für kindliche Hörstörungen, wenn das Hörscreening auffällig war.',
  ),
  'palmares_greifen': GlossaryEntry(
    'Palmares, radial betontes Greifen',
    'Das Baby greift mit der ganzen Handfläche, wobei Daumen und Zeigefingerseite schon stärker mitarbeiten.',
  ),
  'petechien': GlossaryEntry(
    'Hämatome und Petechien',
    'Hämatome sind blaue Flecken. Petechien sind winzige, punktförmige Einblutungen in der Haut.',
  ),
  'ph_nabelarterie': GlossaryEntry(
    'pH-Wert (Nabelarterie)',
    'Säurewert des Blutes aus der Nabelschnur direkt nach der Geburt. Er zeigt, ob das Baby während der Geburt ausreichend mit Sauerstoff versorgt war.',
  ),
  'plaque': GlossaryEntry(
    'Plaque',
    'Zahnbelag aus Bakterien und Essensresten. Wird er nicht weggeputzt, kann er Karies und Zahnfleischentzündungen verursachen.',
  ),
  'ploetzlicher_kindstod': GlossaryEntry(
    'Plötzlicher Kindstod',
    'Seltener, unerwarteter Tod eines Säuglings im Schlaf. Das Risiko sinkt zum Beispiel durch Schlafen in Rückenlage im eigenen Bettchen im Elternschlafzimmer und eine rauchfreie Umgebung.',
  ),
  'ppm_fluorid': GlossaryEntry(
    'ppm Fluorid',
    'ppm (parts per million) gibt an, wie viel Fluorid in der Zahnpasta enthalten ist. 1.000 ppm ist die übliche Menge in Kinderzahnpasta.',
  ),
  'praenataldiagnostik': GlossaryEntry(
    'Pränatale Diagnostik',
    'Untersuchungen des ungeborenen Kindes während der Schwangerschaft, zum Beispiel spezielle Ultraschalluntersuchungen.',
  ),
  'pulsoxymetrie': GlossaryEntry(
    'Pulsoxymetrie',
    'Mit einem kleinen Lichtsensor am Fuß wird schmerzlos gemessen, wie viel Sauerstoff im Blut ist. Ein zu niedriger Wert kann auf einen Herzfehler hinweisen.',
  ),
  'pupillenstatus': GlossaryEntry(
    'Pupillenstatus',
    'Vergleich von Größe, Form und Reaktion auf Licht bei beiden Pupillen.',
  ),
  'rachitis': GlossaryEntry(
    'Rachitis',
    'Knochenerweichung durch Vitamin-D-Mangel. Deshalb bekommen Säuglinge vorbeugend Vitamin D.',
  ),
  'rachitis_karies_prophylaxe': GlossaryEntry(
    'Rachitis- und Kariesprophylaxe',
    'Vorbeugung mit Vitamin D gegen Knochenerweichung (Rachitis) und mit Fluorid gegen Karies, im ersten Lebensjahr meist als Tablette.',
  ),
  'reifezeichen': GlossaryEntry(
    'Reifezeichen',
    'Körperliche Merkmale wie Haut, Ohrknorpel oder Fußsohlenfalten, an denen man erkennt, wie reif ein Neugeborenes ist.',
  ),
  'saugreflex': GlossaryEntry(
    'Saugreflex',
    'Angeborener Reflex: Berührt man die Lippen des Babys, beginnt es zu saugen.',
  ),
  'schaedelnaehte': GlossaryEntry(
    'Schädelnähte',
    'Verbindungen zwischen den Schädelknochen, die das Wachstum des Kopfes ermöglichen. Geprüft wird, ob sie zu früh verknöchert oder auffällig weit sind.',
  ),
  'schluesselbeine': GlossaryEntry(
    'Schlüsselbeine',
    'Die Schlüsselbeine werden abgetastet, weil sie bei der Geburt brechen können. Ein solcher Bruch heilt meist schnell und ohne Folgen.',
  ),
  'schreitautomatismus': GlossaryEntry(
    'Schreitautomatismus',
    'Angeborener Reflex: Hält man das Neugeborene aufrecht mit den Füßen auf eine Unterlage, macht es Schreitbewegungen.',
  ),
  'schutzimpfungs_richtlinie': GlossaryEntry(
    'Schutzimpfungs-Richtlinie',
    'Regelung des G-BA, welche Impfungen die gesetzlichen Krankenkassen bezahlen. Sie orientiert sich an den Empfehlungen der Ständigen Impfkommission (STIKO).',
  ),
  'screeningaudiometrie': GlossaryEntry(
    'Screeningaudiometrie',
    'Hörtest mit Kopfhörern: Das Kind zeigt an, wann es leise Töne in verschiedenen Tonhöhen hört.',
  ),
  'sehtest': GlossaryEntry(
    'Sehtest',
    'Jedes Auge wird einzeln geprüft, während das andere abgedeckt ist. Das Kind erkennt und zeigt Bilder oder Zeichen in 3 Metern Abstand.',
  ),
  'spontanmotorik': GlossaryEntry(
    'Spontanmotorik',
    'Bewegungen, die ein Baby von sich aus macht. Ihre Vielfalt und Flüssigkeit geben Hinweise auf die Entwicklung des Nervensystems.',
  ),
  'ssw': GlossaryEntry(
    'SSW',
    'Schwangerschaftswoche: gibt an, in welcher Woche und an welchem Tag der Schwangerschaft das Baby geboren wurde. Ab 37+0 gilt ein Kind als reif geboren.',
  ),
  'stereo_test': GlossaryEntry(
    'Stereo-Test',
    'Prüfung des räumlichen Sehens mit speziellen Bildkarten, deren Motive nur beim Sehen mit beiden Augen räumlich hervortreten.',
  ),
  'strabismus_amblyopie': GlossaryEntry(
    'Strabismus, Amblyopie, Katarakt',
    'Strabismus bedeutet Schielen, Amblyopie eine Sehschwäche eines Auges, die oft durch Schielen entsteht. Eine Katarakt ist eine Trübung der Augenlinse (grauer Star).',
  ),
  'stuhlfarbkarte': GlossaryEntry(
    'Stuhlfarbkarte',
    'Farbtafel im Gelben Heft, mit der Eltern in den ersten Lebenswochen die Stuhlfarbe ihres Babys vergleichen. Was bei welchem Feld zu tun ist, steht auf der Karte im Heft.',
  ),
  'teoae': GlossaryEntry(
    'TEOAE',
    'Transitorisch evozierte otoakustische Emissionen: Eine kleine Sonde im Ohr sendet leise Klicks und misst das „Echo“ des gesunden Innenohrs. Der Test dauert nur kurz und tut nicht weh.',
  ),
  'thoraxkonfiguration': GlossaryEntry(
    'Thoraxkonfiguration',
    'Form des Brustkorbs, zum Beispiel ob er symmetrisch ist oder eine Trichter- oder Kielbrust vorliegt.',
  ),
  'traktionsreaktion': GlossaryEntry(
    'Traktionsreaktion',
    'Das Baby wird an den Händen langsam aus der Rückenlage hochgezogen. Beobachtet wird, wie gut es den Kopf mitnimmt und die Arme beugt.',
  ),
  'vitamin_k': GlossaryEntry(
    'Vitamin-K-Prophylaxe',
    'Vitamin K ist wichtig für die Blutgerinnung. Neugeborene bekommen es vorbeugend als Tropfen, um seltene, aber gefährliche Blutungen zu verhindern.',
  ),
  'vorbeugetest': GlossaryEntry(
    'Vorbeugetest',
    'Das Kind beugt sich mit gestreckten Beinen nach vorn. So lässt sich eine seitliche Verkrümmung der Wirbelsäule (Skoliose) erkennen.',
  ),
  'zahnaerztliche_frueherkennung': GlossaryEntry(
    'Zahnärztliche Früherkennungsuntersuchung',
    'Kostenlose Vorsorgeuntersuchungen Z1 bis Z6 in der Zahnarztpraxis, vom 6. Lebensmonat bis zum 6. Geburtstag.',
  ),
  'zweitscreening': GlossaryEntry(
    'Zweite Blutabnahme beim Neugeborenen-Screening',
    'Wurde das erste Blut sehr früh abgenommen oder ist das Baby sehr früh geboren, ist eine zweite Blutabnahme nötig, damit das Ergebnis zuverlässig ist.',
  ),
  'zyanose': GlossaryEntry(
    'Zyanose',
    'Bläuliche Verfärbung von Haut oder Lippen, die auf zu wenig Sauerstoff im Blut hinweisen kann.',
  ),
  'auffrischimpfung': GlossaryEntry(
    'Auffrischimpfung',
    'Spätere Impfung, die einen bereits aufgebauten Schutz wieder verstärkt, z. B. gegen Tetanus und Keuchhusten im Schulalter.',
  ),
  'charge': GlossaryEntry(
    'Chargennummer',
    'Herstellungsnummer des Impfstoffs. Sie steht als Aufkleber im Impfausweis und hilft, eine Impfung eindeutig nachzuvollziehen.',
  ),
  'fruehgeborene_3plus1': GlossaryEntry(
    'Impfschema für Frühgeborene (3+1)',
    'Kinder, die vor der 37. Schwangerschaftswoche geboren wurden, bekommen bei 6-fach- und Pneumokokken-Impfung eine zusätzliche Impfung im 3. Lebensmonat.',
  ),
  'grundimmunisierung': GlossaryEntry(
    'Grundimmunisierung',
    'Die ersten Impfungen einer Impfserie, mit denen der Schutz aufgebaut wird.',
  ),
  'hpv': GlossaryEntry(
    'HPV (Humane Papillomviren)',
    'Viren, die u. a. Gebärmutterhalskrebs und andere Krebsarten verursachen können. Die STIKO empfiehlt die Impfung für Mädchen und Jungen zwischen 9 und 14 Jahren.',
  ),
  'masernschutz_ifsg': GlossaryEntry(
    'Masernschutz (Infektionsschutzgesetz)',
    'Für den Besuch von Kita und Schule muss ein Masernschutz nachgewiesen werden. Als Nachweis gilt der Impfausweis oder ein ärztliches Zeugnis – nicht ein Eintrag in einer App.',
  ),
  'meningokokken_acwy': GlossaryEntry(
    'Meningokokken ACWY',
    'Bakterien, die Hirnhautentzündung und Blutvergiftung auslösen können. Seit 2026 empfiehlt die STIKO eine Impfung gegen die Gruppen A, C, W und Y für alle Jugendlichen zwischen 12 und 14 Jahren.',
  ),
  'meningokokken_b': GlossaryEntry(
    'Meningokokken B',
    'Häufigste Meningokokken-Gruppe bei Säuglingen und Kleinkinden in Deutschland. Die Impfung wird ab dem 2. Lebensmonat empfohlen.',
  ),
  'mmr': GlossaryEntry(
    'Masern, Mumps, Röteln (MMR)',
    'Kombinationsimpfung gegen drei Viruserkrankungen. Zwei Impfungen im 2. Lebensjahr bauen einen langanhaltenden Schutz auf; oft zusammen mit Windpocken (MMRV).',
  ),
  'nachholimpfung': GlossaryEntry(
    'Nachholimpfung',
    'Eine Impfung, die später als im Impfkalender vorgesehen gegeben wird. Für viele Impfungen gibt es dafür eine Altersgrenze.',
  ),
  'passive_immunisierung': GlossaryEntry(
    'Passive Immunisierung',
    'Statt den Körper selbst Abwehrstoffe bilden zu lassen (Impfung), werden fertige Antikörper gegeben. Der Schutz wirkt sofort, hält aber nur einige Monate.',
  ),
  'pneumokokken': GlossaryEntry(
    'Pneumokokken',
    'Bakterien, die bei Säuglingen u. a. Lungen-, Mittelohr- und Hirnhautentzündung auslösen können.',
  ),
  'rotaviren': GlossaryEntry(
    'Rotaviren',
    'Häufigste Ursache schwerer Magen-Darm-Infektionen bei Säuglingen. Die Impfung ist eine Schluckimpfung und muss früh begonnen werden.',
  ),
  'rsv_prophylaxe': GlossaryEntry(
    'RSV-Prophylaxe',
    'RSV (Respiratorisches Synzytial-Virus) verursacht vor allem im Winter Atemwegsinfekte, die für Säuglinge gefährlich sein können. Die STIKO empfiehlt für alle Neugeborenen eine einmalige Gabe von Antikörpern vor bzw. in ihrer ersten RSV-Saison.',
  ),
  'sechsfach_impfung': GlossaryEntry(
    '6-fach-Impfung',
    'Kombinationsimpfung gegen Tetanus, Diphtherie, Keuchhusten, Haemophilus influenzae Typ b (Hib), Kinderlähmung und Hepatitis B.',
  ),
  'stiko': GlossaryEntry(
    'STIKO',
    'Ständige Impfkommission am Robert Koch-Institut. Sie gibt jedes Jahr den Impfkalender mit den empfohlenen Standardimpfungen heraus.',
  ),
  'varizellen': GlossaryEntry(
    'Windpocken (Varizellen)',
    'Ansteckende Viruserkrankung mit juckendem Ausschlag. Zwei Impfungen im 2. Lebensjahr, oft als Kombination mit MMR.',
  ),
};
