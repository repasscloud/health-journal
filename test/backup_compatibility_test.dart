import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/data/repositories/native_journal_repository.dart';
import 'package:health_journal/domain/medication.dart';
import 'package:health_journal/domain/records.dart';
import 'package:health_journal/platform/backup/journal_backup.dart';
import 'package:health_journal/platform/security/native_store.dart';

import 'installation_key_test.dart' show MemoryKeyStore;

/// Backups made by earlier releases must keep restoring. Each committed
/// fixture holds fictional data only. When the schema changes, keep these
/// files and teach restore to migrate them (ADR 0010; audit N-10).
void main() {
  test(
    'a schema v4 backup from release 1.0 restores with every record',
    () async {
      final file = File('test/fixtures/backup_v4.healthbak').readAsBytesSync();
      const backup = JournalBackup();
      final preview = await backup.inspect(
        file,
        'Fictional fixture backup password',
      );
      expect(preview.counts['medications'], 1);
      expect(preview.counts['medication_events'], 1);
      expect(preview.counts['pain_markers'], 1);
      expect(preview.counts['measurements'], 1);

      final directory = Directory.systemTemp.createTempSync(
        'fictional_compat_',
      );
      addTearDown(() => directory.deleteSync(recursive: true));
      final db = await NativeStore.openJournalAt(directory, MemoryKeyStore());
      addTearDown(db.close);
      await backup.restoreInto(db, preview);
      final repo = await NativeJournalRepository.load(db);

      expect(repo.unreadableEntries, 0);
      final medication = repo.medications.single;
      expect(medication.name, 'Fictional fixture tablet');
      expect(medication.startedAt, DateTime.utc(2026, 11, 30, 13));
      expect(repo.regimens.single.rules.single.localTime, '08:00');
      final dose = repo.administrations.single;
      expect(dose.status, AdministrationStatus.taken);
      expect(dose.originalZoneLabel, 'Australia/Sydney');
      expect(dose.medicationSnapshot?.name, 'Fictional fixture tablet');
      final pain = repo.symptoms.single.pain.single;
      expect(
        (pain.assetVersion, pain.view, pain.x, pain.radius),
        ('v2', 'back', .5, .05),
      );
      final reading = repo.measurements.single;
      expect(
        (reading.kind, reading.value, reading.secondary),
        (MeasurementKind.bloodPressure, 120, 80),
      );
    },
  );
}
