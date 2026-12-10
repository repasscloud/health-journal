import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/data/demo/demo_repository.dart';
import 'package:health_journal/domain/medication.dart';
import 'package:health_journal/domain/records.dart';
import 'package:health_journal/features/reports/journal_csv.dart';

void main() {
  test(
    'CSV retains canonical values, marker versions and revision provenance',
    () {
      final repository = DemoRepository(richFixture: true);
      final medication = repository.medications.first;
      final now = DateTime.utc(2026, 11, 19);
      repository.recordAdministration(
        Administration(
          id: 'fixture-dose',
          medicationId: medication.id,
          medicationNameSnapshot: medication.name,
          status: AdministrationStatus.skipped,
          recordedAt: now,
          occurredAt: now,
          amount: 1,
          unit: 'tablet',
          originalZoneLabel: 'Australia/Adelaide',
          originalOffsetMinutes: 630,
        ),
      );
      repository.addSymptom(
        SymptomEntry(
          id: 'fixture-symptom',
          title: 'Fictional "label", with comma',
          onsetAt: now,
          recordedAt: now,
          notes: '  =SUM(1,2)\nFictional text',
        ),
      );
      final bytes = journalCsv(repository);
      expect(bytes.take(3), [0xEF, 0xBB, 0xBF], reason: 'UTF-8 BOM for Excel');
      final csv = utf8.decode(bytes.skip(3).toList());
      expect(csv, startsWith('"record_type","id","related_id","occurred_utc"'));
      expect(csv, contains('"Fictional ""label"", with comma"'));
      expect(csv, contains('''"'  =SUM(1,2)\nFictional text"'''));
      expect(csv, contains('"administration_correction","review-correction"'));
      expect(csv, contains('"Australia/Adelaide","630"'));
      expect(csv, contains('"pain_marker","review-front","review-symptom"'));
      expect(csv, contains('"v1","front","0.5","0.3"'));
      expect(csv, contains('"weight","manual","72.0","","kg"'));
      expect(csv, endsWith('\r\n'));
    },
  );

  test('CSV medication rows carry every detail and the start date', () {
    final repository = DemoRepository();
    repository.saveMedication(
      Medication(
        id: 'fictional-detailed',
        name: 'Fictional detailed',
        strength: '5',
        strengthUnit: 'µg',
        form: 'Tablet',
        genericName: 'Fictional generic',
        brand: 'Fictional brand',
        reason: 'Fictional reason',
        prescribedBy: 'Fictional prescriber',
        createdAt: DateTime.utc(2026, 12, 1),
        startedAt: DateTime.utc(2026, 11, 1),
        stoppedAt: DateTime.utc(2026, 12, 5),
      ),
    );
    repository.addSymptom(
      SymptomEntry(
        id: 'fictional-pattern',
        title: 'Fictional pattern',
        onsetAt: DateTime.utc(2026, 12, 1),
        recordedAt: DateTime.utc(2026, 12, 1),
        pattern: 'intermittent',
      ),
    );
    final csv = utf8.decode(journalCsv(repository).skip(3).toList());
    final row = csv
        .split('\r\n')
        .firstWhere((line) => line.contains('fictional-detailed'));
    expect(row, contains('"2026-11-01T00:00:00.000Z"'));
    for (final expected in [
      'Strength: 5 µg',
      'Generic name: Fictional generic',
      'Brand: Fictional brand',
      'Reason: Fictional reason',
      'Prescribed by: Fictional prescriber',
      'Stopped: 2026-12-05T00:00:00.000Z',
      'Added to journal: 2026-12-01T00:00:00.000Z',
    ]) {
      expect(csv, contains(expected));
    }
    expect(csv, contains('Pattern: intermittent'));
  });
}
