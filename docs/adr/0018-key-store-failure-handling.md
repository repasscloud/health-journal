# ADR 0018 — Key-store failure handling and journal recovery

Status: accepted. Amends ADR 0008 (Android production composition) and
ADR 0012 (forgotten-PIN reset).

## Context

flutter_secure_storage defaults `AndroidOptions.resetOnError` to `true`.
With that default, any Keystore or decryption error during a read deletes
every stored entry, including the journal's database key and the PIN
state. The fail-closed opener (ADR 0002, ADR 0006) then refuses to create
a replacement key. The journal becomes permanently unreadable, the PIN
gate silently disappears, and the "Journal unavailable" screen offered
only "Try again".

## Decision

- The secure store passes `AndroidOptions(resetOnError: false)`. Errors
  surface to Dart instead of deleting entries. The storage namespace and
  ciphers are unchanged, so existing installations keep their key.
- `InstallationKeyService` never treats a key-store exception as an
  absent key and never mints a key after a failed read.
- Open failures are classified (`JournalOpenFailure`): key store
  unavailable, key missing, key unreadable, journal missing with recovery
  files, unsupported newer schema, failed validation, unreadable lock
  settings, or unknown. `JournalOpenException` extends `StateError`, so
  existing fail-closed callers are unchanged.
- The recovery screen explains the specific case, always offers
  "Try again", and offers "Erase and start over" behind the same typed
  ERASE confirmation used by the forgotten-PIN reset. After the erase, the
  first-run screen offers "Restore existing backup". Erase is not offered
  for a journal written by a newer schema, where updating the app is the
  fix.
- Nothing is deleted automatically in any failure case.

## Consequences

- A transient Keystore error is now recoverable by retrying instead of
  destroying the key.
- A genuinely lost key still cannot be recovered on the device; a
  portable backup remains the only route back (ADR 0010).
- Restoring directly over an unreadable journal is not offered, because
  the journal cannot be opened to stage the replacement. The user erases,
  then restores from first run.
- Physical-device verification of a forced Keystore error remains
  outstanding.
