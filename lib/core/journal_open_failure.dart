/// Why the protected journal could not be opened. Every case leaves existing
/// records untouched; the UI explains the case and offers explicit recovery.
enum JournalOpenFailure {
  /// The platform key store threw (for example a transient Keystore error).
  keyStoreUnavailable,

  /// A journal exists but the device no longer holds its key.
  keyMissing,

  /// A stored key exists but is malformed.
  keyUnreadable,

  /// Recovery files exist without the main journal file.
  journalMissing,

  /// The journal was written by a newer, unsupported schema.
  unsupportedSchema,

  /// The journal failed its integrity or foreign-key checks.
  validationFailed,

  /// The app-lock settings could not be read.
  lockSettingsUnreadable,

  /// Any other failure.
  unknown,
}

/// A classified open failure. Extends [StateError] so existing fail-closed
/// callers and tests that expect a state error keep their behaviour.
final class JournalOpenException extends StateError {
  JournalOpenException(this.failure, super.message);
  final JournalOpenFailure failure;

  static JournalOpenFailure classify(Object error) =>
      error is JournalOpenException
      ? error.failure
      : JournalOpenFailure.unknown;
}
