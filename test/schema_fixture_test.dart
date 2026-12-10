import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/data/schema/journal_database.dart';
import 'package:health_journal/platform/security/native_store.dart';

import 'installation_key_test.dart' show MemoryKeyStore;

String _normal(String sql) => sql
    .replaceFirst(RegExp('IF NOT EXISTS ', caseSensitive: false), '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim()
    .replaceFirst(RegExp(r';$'), '');

void main() {
  test('the current schema matches its committed fixture', () async {
    // Changing the schema needs a version bump, a migration, a new
    // test/fixtures/schema_vN.json (drift_dev schema dump) and a backup
    // compatibility plan (backups record the schema version they hold).
    final fixture = File(
      'test/fixtures/schema_v${JournalDatabase.currentSchemaVersion}.json',
    );
    expect(
      fixture.existsSync(),
      isTrue,
      reason: 'Export the schema with drift_dev schema dump.',
    );
    final expected = {
      for (final entity
          in (jsonDecode(fixture.readAsStringSync())
                  as Map<String, dynamic>)['fixed_sql']
              as List)
        entity['name'] as String: _normal(
          ((entity['sql'] as List).single as Map)['sql'] as String,
        ),
    };

    final directory = Directory.systemTemp.createTempSync('fictional_schema_');
    addTearDown(() => directory.deleteSync(recursive: true));
    final db = await NativeStore.openJournalAt(directory, MemoryKeyStore());
    addTearDown(db.close);
    final actual = {
      for (final row
          in await db
              .customSelect(
                "SELECT name, sql FROM sqlite_master "
                "WHERE sql IS NOT NULL AND name NOT LIKE 'sqlite_%'",
              )
              .get())
        row.read<String>('name'): _normal(row.read<String>('sql')),
    };
    expect(actual, expected);
  });
}
