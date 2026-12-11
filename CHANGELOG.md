# Changelog

## Unreleased

### Documentation

- IMPLEMENTATION_STATUS records the signed v1.0.1 bundle (checksum,
  signer, manifest), the Play-equivalent install and smoke test on the
  Galaxy A14, and the owner's remaining Play Console steps.

## [1.0.1] - 2026-12-12

### Fixed

- Turning on "Local reminders" in a regimen now asks for Android
  notification permission when it is off. If it is denied, the form keeps
  the reminder plan and says that no reminders will appear until
  notifications are allowed in Settings → Reminders. Previously reminders
  could be switched on and stay silent.
- Counts now use the singular for one item: the backup preview shows
  "1 medication" and "1 measurement", and Today shows "1 dose record" and
  "1 symptom logged", instead of "1 medications" or "1 Measurements".
- The "Journal unavailable" screen no longer says Android secure storage
  "did not respond" when the stored key can't be read. A corrupted key
  causes the same error, so the text now says what to try first and that a
  damaged key needs a portable backup to recover (ADR 0018 amended).
- PIN retry waits can no longer be skipped by moving the Android clock
  forward: while the phone stays on, the wait uses the clock since boot.
  Moving the clock back can no longer extend a wait beyond its delay. The
  longest wait is now the intended 300 seconds, and the unlock screen counts
  down the remaining time.
- Android secure storage no longer erases the journal key after a Keystore
  error. The "Journal unavailable" screen now explains the specific cause and
  offers retry or a confirmed erase before restoring a backup (ADR 0018).
- Stopped, paused and not-yet-started medications no longer produce
  reminders or Today schedule entries. Lists show their status, and the
  "Record medication" chooser hides archived medications and explains when
  none can be recorded.
- Android reminders now survive a manual clock change and an app update:
  the private reminder queue is replayed instead of cleared. A time-zone
  change still recalculates reminders.
- A scheduled dose whose time falls in a daylight-saving gap (for example
  02:30 on the spring-forward day) now moves forward by the gap instead of
  disappearing from Today and reminders.
- Android backups, PDFs and CSVs are written in truncating mode and read
  back to confirm every byte before success is reported. Replacing a larger
  existing file could previously leave a corrupt backup on some providers.
- Medications with the form "Other" can now have a regimen: the regimen
  dialog asks for the dose unit instead of disabling Save.
- Regimen save errors now say what to fix (repeated times, missing times or
  weekdays, overlapping dates) instead of a generic message.
- PDF reports use local calendar days and print times in local time with
  their UTC offset instead of UTC only. Symptoms that began earlier and are
  still ongoing are now included, and marked ongoing.
- PDF reports show readable statuses, schedule types, amounts and weekdays,
  and no longer print internal entry, plan or slot identifiers.
- The timeline no longer labels every regimen "unconfirmed", and searching
  "Unconfirmed" now finds unconfirmed doses.
- CSV exports start with a UTF-8 byte-order mark so Excel shows °C, µg and
  accented text correctly. Medication rows now include generic name, brand,
  reason, prescriber and paused/stopped dates, and `occurred_utc` holds the
  start date rather than the date the entry was added. Symptom rows include
  the pattern. Columns are documented in docs/csv-export.md.
- One damaged or unexpected stored entry no longer stops the whole Android
  journal from opening. Unreadable entries are skipped, left unchanged and
  kept in backups, and Today says how many could not be shown (ADR 0019).
- Pain-marker numbers on saved maps and in the symptom form use dark text
  on the light dark-theme severity colours, meeting WCAG AA contrast
  (previously white on light fills, about 1.5–2:1).
- Medication, regimen and dose-time errors are announced by TalkBack and
  shown in the error colour.
- Today updates on its own when a scheduled dose becomes overdue, at
  midnight and when the app returns to the foreground, instead of showing
  the state from when it was last opened.
- Dose and regimen cards in the timeline link to their medication.
- Reports and exports show progress and disable their buttons while a file
  is being prepared, instead of silently ignoring further taps.
- The web demo sets a Content Security Policy that allows only its own
  origin and Flutter's CanvasKit and font hosts, and a browser test fails
  on any violation or any other host. Demo medications have readable names
  ("Sample as-needed medication" instead of "Sample prn medication").
- Saved PDFs, CSVs and backups suggest a dated file name (for example
  `health-journal-report-2026-12-10.pdf`) instead of always offering to
  replace the previous file.

### Added

- Settings → About Health Journal shows the app version, a plain statement
  that the app is not a medical device or medical advice, urgent-care
  guidance, the RxTerms attribution and open-source licences.
- The first-run screen includes urgent-care guidance, and PDF reports carry a
  "Self-reported record. Not medical advice." footer.

### Changed

- The Android build uses the Kotlin support built into Android Gradle
  Plugin 9 instead of the deprecated `org.jetbrains.kotlin.android` plugin
  path (`android.builtInKotlin` is now `true`, set explicitly so the
  `flutter build` migrator does not re-add `false`), and configures the app
  through the public `ApplicationExtension` DSL. Gradle runs with
  `--enable-native-access=ALL-UNNAMED`, which silences the JDK restricted
  method warnings. `android.newDsl=false` stays because the Flutter Gradle
  plugin cannot yet apply under the new DSL.
- IMPLEMENTATION_STATUS.md records the v1.0.0 tag and the 1.0.1
  remediation pull requests, with what was verified and what still needs a
  device.

### Documentation

- The changelog now has dated release sections. Entries that were already
  in v1.0.0 (tagged 30 November 2026) form `[1.0.0]`; later changes form
  `[1.0.1]`.
- Recorded the 24 November 2026 physical Android acceptance gates on a
  Galaxy A14 5G: record and symptom history (#16, #18), and report,
  backup, restore and deletion. The status and release-acceptance documents
  now include this evidence.
- Recorded the 11 December 2026 device gate for the 1.0.1 fixes on the
  Galaxy A14 5G: a Keystore error that can be recovered from, reminders after an
  app update and a clock change, overwriting a larger backup and then
  restoring it, and PIN waits after clock changes. Also recorded an
  emulator smoke test on Android 7.0, 9, 11 and 13 (API 24, 28, 30 and 33).
- Recaptured the Google Play phone Today screenshot and all tablet and
  foldable screenshots with fictional data, so they show the 1.0.1 singular
  counts. The assets README now says that no screenshot shows a sample-data
  banner, and gives the emulator sizes and densities used.
- `docs/android-compatibility.md` explains why API 24–28 log an
  "Impeller opt-out deprecated" warning: Flutter only uses Impeller from
  API 29, and the app sets no opt-out. It also says what to check before a
  Flutter upgrade. The TalkBack check is now recorded as partly automated
  and still needing a human listen.

### Tests

- `test/fixtures/schema_v4.json` records the current schema, and a test
  fails if the live schema drifts from it without a version bump.
- `test/fixtures/backup_v4.healthbak` is a fictional backup in the 1.0
  format. A test restores it and checks every record, so future schema
  changes must keep existing backups restorable.
- A confirmed restore into a populated journal is checked to leave every
  table identical to the backup (no merged rows, settings or audit events),
  and an unconfirmed restore is checked to change nothing.
- `tool/android_release_check.py` checks an APK or AAB against the Google
  Play gates (16 KB native alignment, target API 36, bundled catalogue) and
  runs in CI. `catalogue.py verify-artifact` now accepts `.aab` files, and
  Gradle refuses to build below target API 36.

## [1.0.0] - 2026-11-30

### Added

- Enabled encrypted single-profile record entry in Android production.
- Added optional Android journal PIN and app-switcher privacy.
- Added opt-in Android regimen reminders and CSV document export.
- Stored display-unit and theme preferences in the encrypted Android journal.
- Added medication revisions, explicit scheduled-dose linkage, symptom edit
  history, and Timeline date filtering and pagination.
- Added illustrated front and back body maps for symptom entry, with distinct
  anatomical landmarks for each view.
- Added a dedicated grayscale Hj branding asset for the in-app header.

### Changed

- New pain observations use body-map v2. Tap detection follows the silhouette
  for each view, and markers use coordinates relative to the rendered map.
  Accessible region buttons place markers inside the new artwork.
- Retained the bundled v1 SVGs and region geometry for existing observations.
- Updated the Hj monogram to grayscale across the startup animation, iOS and
  iPadOS app icons, Android legacy and adaptive launchers, and the web favicon
  and PWA icons. Updated the launcher design previews to match.
- Kept one Timeline filter active at all times and added spacing between
  wrapped filter rows.

### Tests

- Added checks for v2 asset selection, silhouette taps, anatomical laterality,
  and compatibility with v1 observations.
- Added coverage for Timeline filter selection and wrapping, and updated the
  startup animation checks for the grayscale palette.
