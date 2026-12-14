// Prüft die Schichtregeln anhand der Importe in lib/.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Externe Pakete, die reines Dart in `domain/` nutzen darf.
const _domainPackages = {'meta', 'intl'};

const _layers = {'data', 'domain', 'application', 'presentation'};

final _directive = RegExp(r"^(?:import|export)\s+'([^']+)'", multiLine: true);

class _Source {
  new(this.path, this.content)
    : imports = [for (final m in _directive.allMatches(content)) m.group(1)!],
      parts = path.split('/');

  /// Pfad relativ zu `lib/`, z. B. `features/notes/presentation/notes_screen.dart`.
  final String path;
  final String content;
  final List<String> imports;
  final List<String> parts;

  /// Interne Importe als Pfade relativ zu `lib/`.
  Iterable<String> get internal =>
      imports.where((i) => i.startsWith('package:uheft/')).map((i) => i.substring('package:uheft/'.length));

  String? get feature => parts.first == 'features' ? parts[1] : null;

  /// Schicht innerhalb eines Features (`data`, `domain`, `application`, `presentation`).
  String? get layer => feature == null || parts.length < 4 ? null : parts[2];

  bool get isDomain => parts.first == 'domain' || layer == 'domain';
}

String? _featureOf(String path) => path.startsWith('features/') ? path.split('/')[1] : null;

String? _layerOf(String path) {
  final parts = path.split('/');
  return parts.first == 'features' && parts.length >= 4 ? parts[2] : null;
}

List<_Source> _sources() {
  final lib = Directory('lib');
  return [
    for (final f in lib.listSync(recursive: true).whereType<File>())
      if (f.path.endsWith('.dart') && !f.path.endsWith('.g.dart') && !f.path.endsWith('database.steps.dart'))
        _Source(f.path.substring(lib.path.length + 1).replaceAll(r'\', '/'), f.readAsStringSync()),
  ]..sort((a, b) => a.path.compareTo(b.path));
}

List<String> _violations(List<_Source> sources) {
  final out = <String>[];
  for (final s in sources) {
    void bad(String rule) => out.add('${s.path}: $rule');

    if (s.feature != null && !_layers.contains(s.layer)) {
      bad('liegt nicht in data/, domain/, application/ oder presentation/');
    }

    if (s.isDomain) {
      for (final i in s.imports) {
        if (i.startsWith('dart:')) continue;
        final pkg = i.startsWith('package:') ? i.substring(8).split('/').first : null;
        if (pkg != null && _domainPackages.contains(pkg)) continue;
        final internal = i.startsWith('package:uheft/') ? i.substring(14) : null;
        final pureInternal =
            internal != null &&
            (internal.startsWith('domain/') || (_featureOf(internal) == s.feature && _layerOf(internal) == 'domain'));
        if (!pureInternal) bad('domain importiert $i');
      }
    }

    for (final i in s.internal) {
      final targetLayer = _layerOf(i);
      if (s.parts.first == 'core' && (i.startsWith('features/') || i.startsWith('app/'))) {
        bad('core importiert $i');
      }
      if (i.startsWith('app/') && s.parts.first != 'app' && s.path != 'main.dart') {
        bad('nur app/ und main.dart dürfen app/ importieren: $i');
      }
      if (s.layer == 'presentation' &&
          (i == 'core/db/daos.dart' || i.startsWith('core/db/daos/') || i == 'core/db/db_providers.dart')) {
        bad('presentation greift auf DAOs zu: $i');
      }
      if (s.layer == 'data' && (targetLayer == 'application' || targetLayer == 'presentation')) {
        bad('data importiert $i');
      }
      if (s.layer == 'application' && targetLayer == 'presentation') {
        bad('application importiert $i');
      }
    }
    if (s.layer == 'presentation' && RegExp(r'\b\w*[dD]aosProvider\b|\b\w+DaoProvider\b').hasMatch(s.content)) {
      bad('presentation nutzt einen DAO-Provider');
    }
  }
  return out;
}

/// Zyklen zwischen Feature-Schichten (z. B. `growth/presentation` → `examination/data` → `growth/presentation`).
/// Dass ein Feature die Daten eines anderen liest und umgekehrt, ist erlaubt.
List<String> _featureCycles(List<_Source> sources) {
  String? node(String path) {
    final layer = _layerOf(path);
    return layer == null ? null : '${_featureOf(path)}/$layer';
  }

  final graph = <String, Set<String>>{};
  for (final s in sources) {
    final from = node(s.path);
    if (from == null) continue;
    for (final i in s.internal) {
      final to = node(i);
      if (to != null && _featureOf(i) != s.feature) (graph[from] ??= {}).add(to);
    }
  }
  final cycles = <String>{};
  for (final start in graph.keys) {
    final stack = [
      [start],
    ];
    final seen = <String>{};
    while (stack.isNotEmpty) {
      final path = stack.removeLast();
      for (final next in graph[path.last] ?? const <String>{}) {
        if (next == start) {
          // Normalisiert: beim alphabetisch kleinsten Knoten beginnen.
          final min = path.indexOf((path.toList()..sort()).first);
          final ring = [...path.sublist(min), ...path.sublist(0, min), path[min]];
          cycles.add('Zyklus: ${ring.join(' → ')}');
        } else if (seen.add(next)) {
          stack.add([...path, next]);
        }
      }
    }
  }
  return cycles.toList()..sort();
}

void main() {
  test('Schichten und Abhängigkeiten in lib/ halten die Regeln ein', () {
    final sources = _sources();
    expect(sources, isNotEmpty);
    final found = [..._violations(sources), ..._featureCycles(sources)];
    expect(found, isEmpty, reason: 'Verstöße gegen die Schichtregeln:\n${found.join('\n')}');
  });
}
