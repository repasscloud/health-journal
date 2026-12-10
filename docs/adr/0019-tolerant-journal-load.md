# ADR 0019 — Tolerant journal load

Status: accepted. Amends ADR 0007 (native record facts and audit history).

## Context

`NativeJournalRepository` rebuilds its read snapshot after every write by
decoding every stored row through the domain constructors and the audit
snapshot JSON. Domain validation is stricter than the SQL constraints: for
example, a medication's `updated_at` earlier than `created_at`, or an
audit snapshot that is not valid JSON. One such row made `load` throw, so
the whole journal failed to open behind the "Journal unavailable" screen,
with no way to see the hundreds of valid entries around it.

Such rows should not exist, but they can come from a future bug, an
interrupted manual repair, or a restore of data written by different code.

## Decision

- Each row is decoded on its own. Decoding failures (`ArgumentError`,
  `FormatException`, `StateError`, `TypeError`, `RangeError`) skip that
  row and add to a count. Database and I/O errors still propagate and
  still fail the open.
- A regimen whose medication was skipped is also hidden and counted, so
  Today and the reminder plan never see an orphaned regimen.
- Skipped rows are never modified or deleted. Backups copy tables directly,
  so they keep the rows.
- `JournalRepository.unreadableEntries` exposes the count. Today shows a
  notice: how many saved entries could not be shown, that nothing was
  changed or deleted, and that backups still include them.
- An unknown stored appearance value falls back to "system".

## Consequences

- One bad row hides only itself, and the person can keep using the
  journal and make a backup.
- A hidden entry is missing from the PDF and CSV until a fixed app version
  can read it. The notice makes this visible rather than silent.
- Write paths that read raw rows directly (for example the regimen overlap
  check) still see skipped rows, so a hidden regimen can still block an
  overlapping new one. That is the safer outcome.
