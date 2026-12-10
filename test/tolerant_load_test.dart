import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/data/repositories/native_journal_repository.dart';
import 'package:health_journal/domain/medication.dart';
import 'package:health_journal/domain/records.dart';
import 'package:health_journal/domain/regimen.dart';
import 'package:health_journal/platform/security/native_store.dart';

import 'installation_key_test.dart' show MemoryKeyStore;

void main() {
  test(
    'damaged rows are skipped and counted, never block opening or change',
    () async {
      final directory = Directory.systemTemp.createTempSync(
        'fictional_tolerant_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final db = await NativeStore.openJournalAt(directory, MemoryKeyStore());
      addTearDown(db.close);
      await NativeStore.initializeProfile(db);
      final time = DateTime.utc(2026, 12, 1);
      final repo = await NativeJournalRepository.load(db);
      for (final id in ['fictional-good', 'fictional-damaged']) {
        await repo.saveMedication(
          Medication(
            id: id,
            name: 'Fictional $id',
            strength: '',
            createdAt: time,
          ),
        );
        await repo.addRegimen(
          Regimen(
            id: '$id-plan',
            medicationId: id,
            amount: 1,
            unit: 'tablet',
            kind: ScheduleKind.fixed,
            effectiveFrom: time,
            rules: [
              ScheduleRule(hour: 8, minute: 0, weekdays: {1, 2, 3, 4, 5, 6, 7}),
            ],
          ),
        );
      }
      await repo.addSymptom(
        SymptomEntry(
          id: 'fictional-symptom',
          title: 'Original',
          onsetAt: time,
          recordedAt: time,
        ),
      );
      await repo.reviseSymptom(
        SymptomEntry(
          id: 'fictional-symptom',
          title: 'Revised',
          onsetAt: time,
          recordedAt: time,
          updatedAt: time.add(const Duration(minutes: 1)),
        ),
      );
      expect(repo.unreadableEntries, 0);

      // Values SQLite accepts but the domain rejects or cannot decode.
      await db.customStatement(
        "UPDATE medications SET updated_at = created_at - 1 WHERE id = 'fictional-damaged'",
      );
      await db.customStatement(
        "UPDATE audit_events SET snapshot = '{' WHERE record_type = 'symptom'",
      );
      Future<List<Map<String, Object?>>> raw() async => [
        for (final row
            in await db
                .customSelect(
                  'SELECT id, updated_at FROM medications ORDER BY id',
                )
                .get())
          row.data,
      ];
      final before = await raw();

      final reopened = await NativeJournalRepository.load(db);
      expect(reopened.medications.map((m) => m.id), ['fictional-good']);
      expect(reopened.regimens.map((r) => r.id), ['fictional-good-plan']);
      expect(reopened.symptoms.single.title, 'Revised');
      expect(reopened.symptomHistory('fictional-symptom'), isEmpty);
      // Damaged medication, its regimen and the unreadable revision snapshot.
      expect(reopened.unreadableEntries, 3);
      expect(await raw(), before, reason: 'skipped rows are never rewritten');

      // Other writes keep working.
      await reopened.addMeasurement(
        Measurement(
          id: 'fictional-pulse',
          kind: MeasurementKind.heartRate,
          value: 64,
          unit: 'bpm',
          measuredAt: time,
          recordedAt: time,
        ),
      );
      expect(reopened.measurements.single.id, 'fictional-pulse');
      expect(reopened.unreadableEntries, 3);
    },
  );
}
