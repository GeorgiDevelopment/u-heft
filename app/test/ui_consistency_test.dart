// Einheitliche Oberfläche: Bildschirme nutzen Theme-Rollen und die Bausteine aus core/widgets
// (AppCard, pickDate, confirm, alert, editText, AppRadius, Gap) statt eigener Stile.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Verboten in `features/*/presentation/` – dahinter steht jeweils der Baustein, der stattdessen gilt.
const _rules = {
  'TextStyle(': 'Textrolle aus dem Theme (textTheme.*, Theme.of(context).muted)',
  'fontSize:': 'Textrolle aus dem Theme',
  'fontWeight:': 'Textrolle aus dem Theme (Gewichte stehen in app_theme.dart)',
  'Color(0x': 'Farbe aus dem ColorScheme bzw. StatusStyle (Inhaltsfarben in *_colors.dart)',
  'BorderRadius.circular(': 'AppRadius',
  'DateTime.now()': 'todayProvider',
  'showDatePicker': 'pickDate bzw. showAppointmentSheet',
  'showTimePicker': 'pickTime',
  'AlertDialog(': 'confirm, alert oder editText',
  'showModalBottomSheet': 'showAppSheet mit AppSheetBody',
};

void main() {
  test('Impf-Benennung nur aus VaccinationTexts – „Impftermin“ gibt es sonst nur im Heft-Katalog', () {
    final literal = RegExp("'[^']*Impftermin");
    final found = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') &&
            !f.path.endsWith('vaccination_texts.dart') &&
            !f.path.endsWith('form_catalog.dart'))
          for (final line in f.readAsLinesSync())
            if (!line.trimLeft().startsWith('//') && literal.hasMatch(line)) '${f.path}: ${line.trim()}',
    ];
    expect(found, isEmpty);
  });

  test('Bildschirme nutzen nur die gemeinsamen Bausteine', () {
    final found = <String>[];
    final files =
        Directory('lib/features')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.contains('/presentation/') && f.path.endsWith('.dart'))
            .where((f) => !f.path.endsWith('_colors.dart'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    for (final f in files) {
      final lines = f.readAsLinesSync();
      for (final (i, line) in lines.indexed) {
        for (final MapEntry(key: pattern, value: instead) in _rules.entries) {
          if (line.contains(pattern)) found.add('${f.path}:${i + 1}: $pattern → $instead');
        }
      }
    }
    expect(found, isEmpty, reason: found.join('\n'));
  });
}
