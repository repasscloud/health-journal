import 'package:flutter_test/flutter_test.dart';
import 'package:health_journal/core/installation_key.dart';
import 'package:health_journal/core/journal_open_failure.dart';

Matcher throwsOpenFailure(JournalOpenFailure failure) => throwsA(
  isA<JournalOpenException>().having((e) => e.failure, 'failure', failure),
);

/// Simulates an Android Keystore or decryption error.
class FailingKeyStore implements InstallationKeyStore {
  FailingKeyStore({this.failReads = true, this.failWrites = false});
  final bool failReads, failWrites;
  String? value;
  int writes = 0;
  @override
  Future<String?> read() async {
    if (failReads) throw Exception('fictional keystore failure');
    return value;
  }

  @override
  Future<void> write(String encodedKey) async {
    if (failWrites) throw Exception('fictional keystore failure');
    value = encodedKey;
    writes++;
  }
}

class MemoryKeyStore implements InstallationKeyStore {
  String? value;
  int writes = 0;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String encodedKey) async {
    value = encodedKey;
    writes++;
  }
}

void main() {
  test('key is random per install and stable across restart', () async {
    final store = MemoryKeyStore();
    final first = await InstallationKeyService(store)
        .load(databaseExists: false);
    expect(
      await InstallationKeyService(store).load(databaseExists: true),
      first,
    );
    expect(store.writes, 1);
    expect(
      await InstallationKeyService(MemoryKeyStore())
          .load(databaseExists: false),
      isNot(first),
    );
  });
  test('lost or malformed key cannot replace existing records', () async {
    final store = MemoryKeyStore();
    await expectLater(
      InstallationKeyService(store).load(databaseExists: true),
      throwsStateError,
    );
    expect(store.writes, 0);
    store.value = 'not a key';
    await expectLater(
      InstallationKeyService(store).load(databaseExists: false),
      throwsStateError,
    );
    expect(store.writes, 0);
  });
  test(
    'missing and malformed keys are classified, never regenerated',
    () async {
      final store = MemoryKeyStore();
      await expectLater(
        InstallationKeyService(store).load(databaseExists: true),
        throwsOpenFailure(JournalOpenFailure.keyMissing),
      );
      store.value = 'not a key';
      await expectLater(
        InstallationKeyService(store).load(databaseExists: true),
        throwsOpenFailure(JournalOpenFailure.keyUnreadable),
      );
      expect(store.writes, 0);
      expect(store.value, 'not a key');
    },
  );
  test('a key store error is reported and never treated as no key', () async {
    for (final databaseExists in [true, false]) {
      final store = FailingKeyStore();
      await expectLater(
        InstallationKeyService(store).load(databaseExists: databaseExists),
        throwsOpenFailure(JournalOpenFailure.keyStoreUnavailable),
      );
      // A read failure must not mint a replacement key.
      expect(store.writes, 0);
    }
  });
  test('a failed first key write creates no key and reports it', () async {
    final store = FailingKeyStore(failReads: false, failWrites: true);
    await expectLater(
      InstallationKeyService(store).load(databaseExists: false),
      throwsOpenFailure(JournalOpenFailure.keyStoreUnavailable),
    );
    expect(store.value, isNull);
  });
}
