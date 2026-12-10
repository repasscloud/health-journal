import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'journal_open_failure.dart';

abstract interface class InstallationKeyStore {
  Future<String?> read();
  Future<void> write(String encodedKey);
}

/// Missing or corrupt installation keys never trigger silent data replacement.
/// Key-store errors are reported, never treated as an absent key.
/// Bootstrap must serialize calls to this service.
final class InstallationKeyService {
  InstallationKeyService(this.store);
  final InstallationKeyStore store;

  Future<Uint8List> load({required bool databaseExists}) async {
    final encoded = await _read();
    if (encoded != null) {
      try {
        final bytes = base64Decode(encoded);
        if (bytes.length != 32) throw const FormatException();
        return bytes;
      } on FormatException {
        throw JournalOpenException(
          JournalOpenFailure.keyUnreadable,
          'Device key is unavailable. Use a portable backup to recover.',
        );
      }
    }
    if (databaseExists) {
      throw JournalOpenException(
        JournalOpenFailure.keyMissing,
        'Device key is unavailable. Existing records were not changed.',
      );
    }
    final random = Random.secure();
    final key = Uint8List.fromList(
      List.generate(32, (_) => random.nextInt(256)),
    );
    final value = base64Encode(key);
    try {
      await store.write(value);
    } on Exception {
      throw _storeUnavailable('Device key could not be saved.');
    }
    if (await _read() != value) {
      throw JournalOpenException(
        JournalOpenFailure.keyStoreUnavailable,
        'Device key could not be verified. No database was created.',
      );
    }
    return key;
  }

  Future<String?> _read() async {
    try {
      return await store.read();
    } on Exception {
      throw _storeUnavailable('Device key store did not respond.');
    }
  }

  static JournalOpenException _storeUnavailable(String detail) =>
      JournalOpenException(
        JournalOpenFailure.keyStoreUnavailable,
        '$detail Existing records were not changed.',
      );
}
