import 'package:flutter_test/flutter_test.dart';
import 'package:uheft/domain/catalog/catalog_types.dart';
import 'package:uheft/domain/catalog/form_catalog.dart';
import 'package:uheft/domain/catalog/glossary.dart';

const _expectedKeys = [
  'U1', 'U2', 'U3', 'U4', 'U5', 'U6', 'U7', 'U7a', 'U8', 'U9', //
  'Z1', 'Z2', 'Z3', 'Z4', 'Z5', 'Z6', //
  'S_PULSOXY', 'S_NBS', 'S_CF', 'S_HEARING', 'S_HIP',
];

/// Zahlenfelder ohne Einheit: Apgar-Punkte, pH-Wert, Anzahl Zwischenmahlzeiten.
bool _isDimensionless(FormItem item) =>
    item.id.contains('.apgar_') || item.id.endsWith('.ph') || item.id.endsWith('.snacks_count');

Iterable<(String, FormItem)> _allItems() sync* {
  for (final MapEntry(:key, :value) in examForms.entries) {
    for (final section in value) {
      for (final item in section.items) {
        yield (key, item);
      }
    }
  }
}

void main() {
  test('enthält alle erwarteten Untersuchungen', () {
    expect(examForms.keys, unorderedEquals(_expectedKeys));
    for (final key in _expectedKeys) {
      expect(examForms[key], isNotEmpty, reason: key);
      for (final section in examForms[key]!) {
        expect(section.items, isNotEmpty, reason: '$key/${section.id}');
      }
    }
  });

  test('Item-IDs sind global eindeutig', () {
    final seen = <String>{};
    final duplicates = <String>[];
    for (final (_, item) in _allItems()) {
      if (!seen.add(item.id)) duplicates.add(item.id);
    }
    expect(duplicates, isEmpty);
  });

  test('Item-IDs haben das richtige Format und Präfix', () {
    final pattern = RegExp(r'^[a-z0-9_.]+$');
    for (final (exam, item) in _allItems()) {
      expect(pattern.hasMatch(item.id), isTrue, reason: item.id);
      expect(item.id, startsWith('${exam.toLowerCase()}.'), reason: item.id);
      expect(item.label.trim(), isNotEmpty, reason: item.id);
    }
  });

  test('Section-IDs sind je Untersuchung eindeutig', () {
    for (final MapEntry(:key, :value) in examForms.entries) {
      final ids = value.map((s) => s.id).toList();
      expect(ids.toSet(), hasLength(ids.length), reason: key);
    }
  });

  test('alle Glossar-Schlüssel existieren', () {
    for (final (_, item) in _allItems()) {
      final key = item.glossaryKey;
      if (key == null) continue;
      expect(glossary.containsKey(key), isTrue, reason: '${item.id} → $key');
    }
  });

  test('Glossar-Einträge sind nicht leer', () {
    for (final MapEntry(:key, :value) in glossary.entries) {
      expect(value.term.trim(), isNotEmpty, reason: key);
      expect(value.explanation.trim(), isNotEmpty, reason: key);
    }
  });

  test('Auswahlfelder haben mindestens zwei Optionen', () {
    for (final (_, item) in _allItems()) {
      if (item.kind == ItemKind.choice) {
        expect(item.options.length, greaterThanOrEqualTo(2), reason: item.id);
        expect(item.options.toSet(), hasLength(item.options.length), reason: item.id);
      } else {
        expect(item.options, isEmpty, reason: item.id);
      }
    }
  });

  test('Zahlenfelder haben eine Einheit (außer dimensionslose)', () {
    for (final (_, item) in _allItems()) {
      if (item.kind != ItemKind.number) continue;
      if (_isDimensionless(item)) {
        expect(item.unit, isNull, reason: item.id);
      } else {
        expect(item.unit, isNotNull, reason: item.id);
      }
    }
  });

  test('Hüfttyp nach Graf bietet die Typen des Hefts an', () {
    final hip = examForms['S_HIP']!.expand((s) => s.items);
    final left = hip.singleWhere((i) => i.id == 's_hip.current.type_left');
    expect(left.options, ['Ia/Ib', 'IIa', 'IIc/D', 'IIIa', 'IIIb', 'IV']);
  });

  group('doppelte Felder', () {
    test('jede ausgeblendete ID existiert im Katalog', () {
      final ids = _allItems().map((e) => e.$2.id).toSet();
      for (final id in supersededFormItems) {
        expect(ids, contains(id), reason: id);
      }
    });

    test('sichtbares Formular enthält keine ausgeblendeten Felder und keine leeren Gruppen', () {
      for (final key in _expectedKeys) {
        final form = visibleForm(key);
        expect(form, isNotEmpty, reason: key);
        for (final section in form) {
          expect(section.groups, isNotEmpty, reason: '$key/${section.id}');
          for (final group in section.groups) {
            expect(group.items, isNotEmpty, reason: '$key/${section.id}/${group.id}');
            expect(group.items.where((i) => supersededFormItems.contains(i.id)), isEmpty);
          }
        }
      }
    });

    test('keine Dopplung mit den Feldern der Ergebnisseite', () {
      // Diese Angaben erfasst die App auf der Ergebnisseite bzw. im Feld „Bemerkungen“.
      const resultLabels = {'vitamin-k-prophylaxe gegeben', 'körpergewicht', 'körperlänge', 'bemerkungen'};
      for (final key in _expectedKeys) {
        final labels = visibleForm(key).expand((s) => s.items).map((i) => i.label.toLowerCase());
        expect(labels.where(resultLabels.contains), isEmpty, reason: key);
      }
    });

    test('innerhalb eines Abschnitts keine gleichnamigen Felder (außer Screenings mit Kontrollmessung)', () {
      for (final key in _expectedKeys.where((k) => !k.startsWith('S_'))) {
        for (final section in visibleForm(key)) {
          final seen = <String>{};
          for (final group in section.groups) {
            for (final item in group.items) {
              final label = '${group.title}/${item.label}'.toLowerCase();
              expect(seen.add(label), isTrue, reason: '$key/${section.id}: ${item.label}');
            }
          }
        }
      }
    });
  });
}
