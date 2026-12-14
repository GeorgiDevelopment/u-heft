import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:uheft/core/db/database.dart';
import 'package:uheft/domain/schedule/schedule_calculator.dart';
import 'package:uheft/features/participation_card/application/pdf_export.dart';

void main() {
  setUpAll(() => initializeDateFormatting('de'));

  final child = Child(
    id: 'c1',
    createdAt: DateTime.utc(2026),
    updatedAt: 'x',
    firstName: 'Mia',
    lastName: '',
    birthDate: DateTime.utc(2026, 3, 15),
    colorValue: 0,
  );

  test('Teilnahmekarte wird als PDF erzeugt', () async {
    final schedule = const ScheduleCalculator().build(
      birthDate: child.birthDate,
      today: DateTime.utc(2026, 10, 2),
      progress: {'U4': ExamProgress(performedDate: DateTime.utc(2026, 6, 25))},
    );
    final bytes = await buildParticipationCard(child: child, schedule: schedule, includeDental: true);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('Heft-Zusammenfassung ohne Untersuchungen', () async {
    final bytes = await buildHeftSummary(
      child: child,
      schedule: const [],
      exams: const {},
      findings: const {},
      measurements: const [],
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('Heft-PDF mit Impfungen und Teilnahmekarte mit Masernschutz', () async {
    final vaccination = Vaccination(
      id: 'v1',
      createdAt: DateTime.utc(2026),
      updatedAt: 'x',
      childId: 'c1',
      date: DateTime.utc(2027, 2, 15),
      vaccine: 'mmr',
      batchNumber: 'AB123',
      source: 'manual',
    );
    final summary = await buildHeftSummary(
      child: child,
      schedule: const [],
      exams: const {},
      findings: const {},
      measurements: const [],
      vaccinations: [vaccination],
    );
    final plain = await buildHeftSummary(
      child: child,
      schedule: const [],
      exams: const {},
      findings: const {},
      measurements: const [],
    );
    expect(summary.length, greaterThan(plain.length));
    final card = await buildParticipationCard(
      child: child,
      schedule: const [],
      includeDental: false,
      measlesDates: [DateTime.utc(2027, 2, 15)],
    );
    expect(String.fromCharCodes(card.take(5)), '%PDF-');
  });
}
