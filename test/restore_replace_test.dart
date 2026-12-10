import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/data/repositories/native_journal_repository.dart';
import 'package:health_journal/data/schema/journal_database.dart'
    show JournalDatabase;
import 'package:health_journal/domain/measurement_units.dart';
import 'package:health_journal/domain/medication.dart';
import 'package:health_journal/domain/records.dart';
import 'package:health_journal/platform/backup/journal_backup.dart';
import 'package:health_journal/platform/security/native_store.dart';

import 'installation_key_test.dart' show MemoryKeyStore;

const _tables = [
  'profile',
  'medications',
  'medication_regimens',
  'medication_schedule_rules',
  'medication_events',
  'symptom_entries',
  'pain_markers',
  'symptom_tags',
  'measurements',
  'journal_notes',
  'audit_events',
  'journal_settings',
];

Future<Map<String, List<Map<String, Object?>>>> _rows(
  JournalDatabase db,
) async => {
  for (final table in _tables)
    table: [
      for (final row
          in await db.customSelect('SELECT * FROM $table ORDER BY rowid').get())
        row.data,
    ],
};

void main() {
  test('confirmed restore into a populated journal replaces every table, never merges', () async {
    final directory = Directory.systemTemp.createTempSync('fictional_replace_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final time = DateTime.utc(2026, 12, 1);

    Future<JournalDatabase> journal(String name) async {
      final db = await NativeStore.openJournalAt(
        Directory('${directory.path}/$name')..createSync(),
        MemoryKeyStore(),
      );
      addTearDown(db.close);
      await NativeStore.initializeProfile(db);
      return db;
    }

    // Journal B: the backup source.
    final source = await journal('source');
    final b = await NativeJournalRepository.load(source);
    await b.saveMedication(
      Medication(
        id: 'b-med',
        name: 'Fictional B',
        strength: '',
        createdAt: time,
      ),
    );
    await b.addSymptom(
      SymptomEntry(
        id: 'b-sym',
        title: 'Fictional B symptom',
        onsetAt: time,
        recordedAt: time,
      ),
    );
    await b.savePreferences(
      const JournalPreferences(appearance: JournalAppearance.dark),
    );
    final expected = await _rows(source);
    const backup = JournalBackup();
    const password = 'Fictional replacement test password';
    final preview = await backup.inspect(
      await backup.create(source, password),
      password,
    );

    // Journal A: already populated, with rows in tables B also uses and in
    // tables B leaves empty.
    final target = await journal('target');
    final a = await NativeJournalRepository.load(target);
    await a.saveMedication(
      Medication(
        id: 'a-med',
        name: 'Fictional A',
        strength: '',
        createdAt: time,
      ),
    );
    await a.addSymptom(
      SymptomEntry(
        id: 'a-sym',
        title: 'Fictional A symptom',
        onsetAt: time,
        recordedAt: time,
      ),
    );
    await a.addMeasurement(
      Measurement(
        id: 'a-measure',
        kind: MeasurementKind.heartRate,
        value: 70,
        unit: 'bpm',
        measuredAt: time,
        recordedAt: time,
      ),
    );
    await a.savePreferences(
      const JournalPreferences(
        units: MeasurementUnits(weight: DisplayUnit.pounds),
      ),
    );
    final before = await _rows(target);
    expect(before['measurements'], isNotEmpty);
    expect(expected['measurements'], isEmpty);

    await expectLater(backup.restoreInto(target, preview), throwsStateError);
    expect(
      await _rows(target),
      before,
      reason: 'unconfirmed restore must not change A',
    );

    await backup.restoreInto(target, preview, replaceConfirmed: true);
    final after = await _rows(target);
    for (final table in _tables) {
      expect(after[table], expected[table], reason: table);
    }
  });
}
