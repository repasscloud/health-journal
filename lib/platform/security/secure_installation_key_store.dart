import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../core/installation_key.dart';

/// Native-only adapter. Never instantiate in web composition.
final class SecureInstallationKeyStore implements InstallationKeyStore {
  const SecureInstallationKeyStore()
    : _key = 'health_journal.installation_database_key.v1';

  const SecureInstallationKeyStore.journalPin()
    : _key = 'health_journal.app_pin.v1';

  /// `resetOnError` defaults to true in flutter_secure_storage, which deletes
  /// every stored entry, including the database key, after any Keystore or
  /// decryption error. Errors must surface instead (see ADR 0018). The storage
  /// location is unchanged, so existing installations keep their key.
  @visibleForTesting
  static const androidOptions = AndroidOptions(resetOnError: false);

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
    aOptions: androidOptions,
  );
  final String _key;
  @override
  Future<String?> read() => _storage.read(key: _key);
  @override
  Future<void> write(String encodedKey) =>
      _storage.write(key: _key, value: encodedKey);
}
