/// Typen, mit denen das gelbe Kinderuntersuchungsheft als Daten beschrieben
/// wird. Item-IDs sind stabil und werden in der Datenbank gespeichert –
/// niemals umbenennen, nur neue hinzufügen.
library;

/// Wie ein Eintrag im Heft angekreuzt wird.
enum ItemKind {
  /// „Zutreffendes bitte ankreuzen!“ – angekreuzt = trifft zu.
  flag,

  /// „Nur Auffälligkeiten ankreuzen!“ – angekreuzt = auffällig.
  abnormality,

  /// „Nur ankreuzen, wenn die Items NICHT erfüllt werden!“ – gespeichert `true` = nicht erfüllt. Die App zeigt es
  /// umgekehrt: Haken = erreicht.
  milestoneNotMet,

  /// Beratungsthema („Bei erweitertem Beratungsbedarf bitte ankreuzen!“).
  adviceTopic,

  /// Genau eine Option aus [FormItem.options].
  choice,

  /// Freitext.
  text,

  /// Zahl mit Einheit [FormItem.unit].
  number,

  /// Datum.
  date,
}

/// Art eines Abschnitts – steuert Darstellung und Reihenfolge in der App.
enum SectionKind { anamnesis, development, interaction, examination, advice, dentalFindings, screening, other }

class FormItem {
  const new(this.id, this.label, {required this.kind, this.hint, this.options = const [], this.unit, this.glossaryKey});

  /// Global eindeutig, z. B. `u4.exam.heart.murmur`.
  final String id;
  final String label;
  final ItemKind kind;

  /// Zusatztext aus dem Heft, z. B. „(z. B. Hämatome, Petechien)“.
  final String? hint;
  final List<String> options;
  final String? unit;

  /// Schlüssel in `glossary.dart` für eine laienverständliche Erklärung.
  final String? glossaryKey;

  /// Gilt ein gesetzter Wert als „bemerkenswert“ (wird in der Übersicht
  /// hervorgehoben)?
  bool get markedMeansNotable =>
      kind == ItemKind.abnormality || kind == ItemKind.milestoneNotMet || kind == ItemKind.flag;
}

class FormGroup {
  const new(this.id, this.title, this.items);

  final String id;

  /// Leer, wenn die Gruppe keine eigene Überschrift hat.
  final String title;
  final List<FormItem> items;
}

class FormSection {
  const new({required this.id, required this.title, required this.kind, required this.groups, this.instruction});

  final String id;
  final String title;
  final SectionKind kind;

  /// Ankreuz-Anweisung aus dem Heft.
  final String? instruction;
  final List<FormGroup> groups;

  Iterable<FormItem> get items => groups.expand((g) => g.items);
}
