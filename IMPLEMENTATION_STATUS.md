# Implementation status

Updated 2026-12-12. Product baseline: README, AGENTS and specifications 01–05 read.
The newest checkpoint is the "v1.0.1 signed release" section at the end of this file.
Earlier sections are a dated log and may describe states that later work changed.

## Milestone 0 — In progress

- Generated Flutter stable iOS/Android/web targets and locked dependencies.
- Applied the grayscale Hj monogram to iOS and iPadOS app icons, Android legacy and adaptive
  launchers (including themed icons), and web demo favicon and PWA icons.
- The in-app header loads its grayscale Hj from a dedicated Flutter branding asset.
- Added shared repository contract, immutable medication/administration models and validation.
- Added injected environment and a volatile fictional demo with five-tab shell, persistent
  demo notice, medication creation with validation and explicit unavailable device features.
- Unavailable Settings rows (privacy, backup, reports, reminders) stay tappable in the
  demo, review and pending builds and show a snackbar explaining the feature is off there.
- Web startup always creates a new repository. No journal browser storage APIs are used.
- The browser demo centres all screens in a 480 logical pixel column on wider
  displays and fills narrower viewports.
- Timeline filters keep one active choice and leave space between wrapped rows.
- Native boot fails closed: personal data entry is unavailable pending encryption proof.
- Added SQLite3MultipleCiphers release-enforced cipher check and encryption probe tests.
- Initial isolated Drift schema/migration includes singleton profile, medications/regimens/events,
  symptoms and independent pain markers with FK/check constraints. Remaining tables/fields are pending.
- Installation-key lifecycle and secure-storage adapter are now composed in `NativeStore`.
  Personal-record bootstrap remains gated. Dedicated fictional probe verifies this opener.
  Lost/corrupt keys and orphaned sidecars fail closed without replacing records.
- iOS protected-directory channel applies complete Data Protection and backup exclusion;
  Android uses an owner-only directory under noBackupFilesDir. iOS runtime attributes,
  lock/unlock and physical-device checks are still required.
- Exported the v1 Drift schema baseline. Unsupported schema opening is tested against an
  encrypted file and retains original bytes, version and records. No supported upgrade
  or crash-tested migration recovery exists yet.
- Android Auto Backup disabled. Brand and application identifiers remain release placeholders.
- ADRs 0001/0002 document dependency order, candidates, protected opener, independent
  record slices, official sources and security gate.
- Corrected pre-existing setup-node action tag typo (`vv7` → verified `v7`) and included
  both native probes in CI formatting. Remote CI has not been run.

## Milestone 1 — Started; fictional demo slices only

- Immutable fixed/course/PRN regimens with explicit device-local weekday/time rules,
  exclusive effective ranges, overlap rejection and in-memory regimen revision.
- Explicit taken/skipped/missed/unknown entry snapshots medication name, amount/unit and
  regimen context. Schedule creation never records intake; PRN has no due times.
- Demo catalogue creation/editing covers generic/brand, form, strength/unit, directions,
  reason, prescriber, notes, start/stop/pause dates and archival, with created/updated UTC
  timestamps and retained prior catalogue objects in memory. IDs/creation dates survive edits.
- Regimen forms support multiple distinct daily times with shared selected weekdays, local
  start dates for historical entry, courses and PRN. Revisions prefill prior dose/times and
  take effect now. Schedule occurrence/DST generation and per-time weekday editing remain.
- Explicit administration forms select historical local date/time, status, actual amount/unit
  and notes. Event time is separate from entered time, including non-taken statuses.
  Corrections append a linked event with required reason; original and superseded events
  remain visible. Immutable catalogue and regimen snapshots survive edits and corrections.
  Confirmation asks users to check existing entries for duplicates; no candidate detection
  or automatic deduplication is implemented.
  Original timezone/offset capture and intended occurrence linkage remain unfinished.
- Symptom form supports multiple independently labelled pain observations; original bundled
  v1 front/back SVGs, normalized coordinates, silhouette rejection, anatomical laterality,
  zoom/pan, accessible text region selection and deletion. Asset/geometry equivalence tested.
- Manual measurement form supports weight, BP, heart rate, temperature, glucose and sleep
  with canonical units/manual provenance. Combined timeline has case-insensitive text search.
- Persistent fictional-data notice on record forms; validation/save errors; narrow-screen
  200% text test. Comprehensive screen-reader/device/golden QA remains outstanding.
- No native record repository is wired. These records exist only in demo memory and reset
  on every page load. Neither milestone 0 nor milestone 1 is complete.

## Verification

- Launcher icons: validated PNG dimensions and PWA mask safe areas. iOS asset catalog
  compilation, Android release resource merges for both flavors, and web release build passed.
- `flutter analyze`: passed.
- `flutter test`: 31 tests passed (domain, widgets, installation keys, encryption, schema retention, body geometry and record flows).
- `flutter build web --release`: passed.
- `flutter build ios --release --no-codesign`: passed.
- `flutter build apk --release`: passed (development signing only; not a store-ready artifact).
- Android API 35 arm64 emulator RELEASE probe: `HEALTH_JOURNAL_ENCRYPTION_PROOF:PASS`.
  This verifies native SQLite encryption in release mode, not physical Android hardware.
- Chrome release demo acceptance: 2 tests passed covering edits/reload, independent tabs,
  no IndexedDB/OPFS records or edited journal text in local/session storage, and manual
  measurement entry/search/reload. Safari/mobile browser QA remains.
- Prior flutter doctor reported incomplete Android licenses and absent CocoaPods; this
  session did not re-audit doctor. The explicit native builds above passed.
- Android API 35 arm64 emulator RELEASE installation-key/store probe: PASS, then PASS
  from a second process after force-stop/relaunch. This tests stored-key reuse, encrypted
  DB/sidecars and reopen. No physical Android Keystore/lock-change proof is claimed.
- iOS 27.0 iPhone 18 Pro SIMULATOR DEBUG encryption probe: PASS, confirmed in
  simulator logs. This bypasses device provisioning and verifies the simulator cipher
  path only; it does not satisfy physical-iPhone release/security acceptance.
- iOS 27.0 iPhone 18 Pro SIMULATOR DEBUG installation-key/protected-store probe:
  PASS in Runner process 52855, then terminate/relaunch and PASS in process 53135
  (2026-11-17 simulator logs). No uninstall or data clear between launches. The probe
  uses NativeStore, retains a fictional sentinel, scans DB/sidecars for plaintext and
  reopens with the stored installation key. This verifies simulator key/store reuse,
  not release mode, hardware Keychain guarantees, effective file-protection attributes,
  locked-device access denial, device passcode/biometric changes or portable recovery.
- iOS release runtime retry: iPhone detected, but signing failed because Apple reported
  the team reached its registered-iPhone limit and no matching provisioning profile existed.
  No physical-iPhone release runtime encryption success is claimed. Physical-device proof on both OSes,
  iOS file protection, lock changes and expanded WAL/temp lifecycle remain required.

## Remaining milestone work

0: iOS native release encryption proof, physical-device checks, protected opener production
bootstrap after proof, complete Drift schema and migration recovery safeguards, complete
fictional fixture and broader CI/platform verification. CI is authored but not run remotely.
1: Catalogue history viewer and broader record editing/audit metadata, original timezone
capture, intended schedule occurrences/DST, marker editing/movement/radius, richer symptom metadata, timeline
filters/pagination, encrypted native repository/schema.
Existing independent demo slices are described above; native restart acceptance is blocked.
2: Real notifications, permission/timezone/DST handling, PIN/biometric lock and privacy.
3: PDF/CSV, OS document providers, benchmarked Argon2id/AES-GCM backup, authenticated
bounded parser, portable restore staging, replacement confirmation and crash recovery.
4: Accessibility/device QA, migration/backup compatibility, release disclosures and branding.

Optional health imports, attachments and desktop are deferred as permitted by the specs.
Offline PWA caching is not enabled; no service worker or offline-install claim is made.
No native production release readiness or complete application is claimed.

## Continuation verification scope

This continuation leaves native entry gated and makes no signing/project changes. iOS
simulator protected-store restart evidence is new; physical-iPhone release proof is still
blocked by the previously observed Personal Team provisioning limit. Android release and
unsigned iOS release builds also passed again in this continuation. Catalogue and
administration additions are volatile demo slices; no schema migration or native record
repository change was made. Prior catalogue versions are retained by the repository but
have no dedicated history browser yet. Full accessibility and physical-device QA remain.

## Review and Android handoff — 2026-11-18

Analysis and all 31 tests passed again. No new platform build or device probe was run
in this review-only continuation; the build/browser/probe results above are prior evidence.
Review found three follow-ups: completed historical courses are blocked by the future-only
end validator; editing domain rules with differing weekdays unions those weekdays across
all times; direct repository administration writes do not enforce regimen effective dates.
These remain unfixed in this snapshot and are prioritised with regression-test guidance in
`NEXT_CONTEXT_PROMPT.md`. The normal Android target still opens the native security gate,
so a separate, visibly fictional review installation is the recommended next slice.
Xcode signing settings were not modified.

## Android fictional review implementation — 2026-11-18

This session fixes all three handoff findings: strict calendar validation permits
completed historical courses with exclusive end after start (revisions require end
after captured revision time); mixed per-rule weekdays are explicitly refused by
the shared-weekday revision UI without changing rules; repository writes/corrections
reject event times outside the referenced regimen's effective range before mutation.
Regression tests cover invalid/normalised dates, inverted ranges, completed-course
form retry, mixed weekday refusal and unchanged lists after invalid direct writes.

Added isolated `review` Android flavor/entry point, package
`com.example.healthjournal.health_journal.fictionalreview`, launcher
`HJ FICTIONAL REVIEW`. Fresh deterministic fictional memory fixture includes
fixed/course/PRN regimens, completed course, skipped/taken history and append-only
correction, a catalogue revision, three front/back pain observations, and six
measurement kinds. Main production entry point remains nativePending; review
requires Android plus its compiled review flavor. Web remains unconditional demo.
Review skips Android native plugin registration and the protected-directory channel.
No keys, record database, reminders, app lock, reports or backup are opened/enabled.
Edits last only for the process; backgrounding does not guarantee reset.

Catalogue history viewer added; regimen/status selection shows effective ranges and
rule weekdays; schedule timeline names retain catalogue-at-regimen-creation names.
Nested forms use the review reset notice. See ADR 0003 and README build/install steps.
Administration optional snapshots/object-identity preservation remain volatile-only;
a stable versioned value snapshot/serialization contract is still required before
native wiring. Full per-time weekday editing, administration-form retry without
losing inputs, original timezone, native persistence/migrations, notifications,
lock, reports and portable backup/restore remain incomplete. No milestone completed.

New checks this session: formatting and analysis passed; 38 unit/widget tests passed;
Android review release APK and production release APK built; web release built;
Chrome's two acceptance tests passed (reload/tab isolation/storage and measurement
entry/search/reset). iOS was not rebuilt or re-probed this session. Xcode signing
and all iOS files are unchanged; no dependencies, commits or pushes were added.
Previous simulator/emulator encryption evidence above is prior evidence, not a new
security claim. Physical-iPhone release/security verification remains blocked by
the prior provisioning limit and continues to gate personal native records.

No physical Android device was present through adb. An API 35 arm64 emulator was
started as supplemental evidence; the previously absent review package installed
without replacement, package/launcher/activity were checked with aapt/dumpsys, and
the fictional review UI launched successfully. No existing personal-data app was
cleared, uninstalled or overwritten. Emulator observations do not establish any
physical-device or production encryption/security acceptance.

Final emulator smoke on the rebuilt review APK: added a fictional 73 kg measurement,
confirmed it alongside the six seeds, force-stopped process 4044 and relaunched in
process 4331, then confirmed canonical 72 kg seed remains and added 73 kg is absent.
No data clear/uninstall was used. Only the review package created in this session was
updated with the final APK. Review notices were checked in the measurement screen;
UI XML/screenshots are under ignored `build/review-evidence/`. Emulator clock was
2026-11-12; host/session date is 2026-11-18. Fixture dates were moved earlier to keep
edits valid on that emulator clock; one old test now preserves the fixture's actual
creation timestamp rather than hardcoding it. Tabs have independent list state so
scrolling Today cannot hide the beginning of More. Final formatting/analysis and all
38 tests passed after these changes; final web release and both Chrome tests passed.

Final review artifact: `build/app/outputs/flutter-apk/app-review-release.apk`
(61.2 MB, local development signing). SHA-256:
`f9e3437fb8cea7b495fd31aee92273e704cc28011f469ce17ea63d5bf3835622`.
APK metadata confirms the separate package/name/activity and minSdk 24, targetSdk 36.
Production APK was built earlier in this session after flavor/channel changes;
subsequent UI/fixture changes are validated by the final review/web builds and tests.

## 2026-11-18 — UI redesign

Redesigned the implemented Flutter screens using the references in
`docs/design/example-pack-20261118`. A shared light/dark Material 3 theme
covers the journal, record forms and the gated native setup screen. Today
prioritises recorded activity and gives direct access to dose, symptom and
measurement entry. The medication catalogue is searchable, with separate
detail pages for regimens, catalogue history and dose corrections. The timeline
has event-type filters, date groups and contextual times. Symptom entry uses
segmented front/back controls and retains accessible region selection.

Dose status is still explicitly chosen. The confirmation form uses the current
time for a new record and the original time for a correction, both editable.
Inline validation keeps values intact when a correction reason, dose or time
needs adjustment. An as-needed regimen supports recording without scheduled
times. Samples now populate the web demo as well as the isolated Android review.
The web demo still seeds a fresh volatile repository on each page load.

The design pack also includes future workflows. Catalogue import, symptom
follow-ups and trends, drawn body areas, reports, reminders, app lock and
portable recovery remain outside this UI pass. The app continues to show
device-feature availability and gate native personal record entry.

Validation: `flutter analyze` and all 38 unit/widget tests passed. Web release
and Android fictional-review release APK built successfully. Both Chrome
acceptance tests passed twice, covering tab isolation, browser storage and
reload reset. Visually checked desktop, 390 px mobile, dark mode and symptom
entry in Chrome. The Android APK is available for device review. This UI pass
did not run an iOS build or repeat the native encryption probes.

### Monochrome appearance and build labels

Adopted WanderConnect's Standard light/dark palette and added a session-only
System, Light and Dark control under More > Appearance. The web demo still
shows the sample-data and reload notice. The Android review launcher is
Health Journal Review and the review notice explains process-reset behaviour.
Shared screens use regular journal labels. The review app keeps its isolated
package ID, and the production storage gate remains in effect.

Flutter analysis, all 39 unit/widget tests and both Chrome acceptance tests
passed. Chrome visual checks covered monochrome light, dark and the body map.

### Medication and pain-map form refinements

Pain type and body-region controls display capitalised labels while retaining
their stored identifiers. The severity slider and numbered body-map markers
use green for 0–5, orange for 6–8 and red for 9–10, with light/dark variants.
Medication form and strength unit use the brief's dropdown options. New
product strengths accept positive decimals and preserve the entered precision.
Existing free-text values remain available when editing earlier records.
These changes keep the current schema and do not add dose calculations.

Static analysis and all 39 unit/widget tests passed, including severity band
boundaries, numeric validation, and the medication field round-trip.
The web release built and both Chrome acceptance tests passed. The Android
review release installed and cold-launched successfully on the USB-connected
Samsung SM-A146P.

### Calendar controls and strength unit labels

Medication start, stop and pause dates and regimen start and end dates use
calendar-only controls. Optional medication dates can be cleared. Recorded
dose dates also use calendar-only mode. Regimen end dates remain exclusive and
must follow the effective start. Strength unit options show the symbol and
full name and continue to save the symbol.
Static analysis, 39 Flutter tests and both Chrome acceptance tests passed.
The updated Android review build installed and launched on the Samsung phone.

### Regimen form spacing

Added 12 logical pixels between fields in Add and Revise regimen, plus gaps
between weekday choices. The form remains scrollable for longer schedules.
Static analysis, 39 Flutter tests and both Chrome acceptance tests passed.
The updated Android review build installed and launched on the Samsung phone.

### Readability and dose correction flow

Reviewed the implemented screens and shared controls. Dose status and
regimen labels are human-readable throughout the relevant flows. Medication
details now separate regimen, dose history and catalogue history. Each dose
shows its status, amount and event time first. Expandable entry details
retain the original medication snapshot, entry time and correction reason.
Timeline cards use separate lines, readable body-region names and severity
colours alongside numeric values. Shared controls have clearer borders,
larger action targets and more generous body text.

Flutter analysis, 39 Flutter tests and both Chrome acceptance tests passed.
The Flutter suite includes 200% text at phone width and the correction
dialog. The updated Android review build installed and launched on the
Samsung phone. Chrome visual checks covered phone and desktop widths.

### Ad-hoc medication intake

Today > Record medication and the medication detail page open an intake
form without requiring a regimen. The event date and time default to when
the form opens and remain editable. The dose is recorded as taken only
after Save dose. The recording form reuses a current regimen's amount and
unit, or uses an unambiguous countable product form for the unit and asks
for the amount. Product strength remains separate. Dose units can be
changed and are requested when no usable default exists. Corrections
still preserve the original event snapshots.

This slice uses the existing nullable regimen reference in the shared
domain and the in-memory review and web repositories. The gated native
database still requires a regimen reference and must be migrated and
validated before supporting this flow with personal records.
Static analysis, 40 Flutter tests, both Chrome acceptance tests and a
phone-width Chrome ad-hoc intake smoke test passed. The updated Android
review build installed and launched on the Samsung phone.

### Android launcher identity

The Android launcher name is **Health Journal** and the application ID and
Kotlin namespace are `com.repasscloud.healthjournal`. The review APK was
installed and cold-launched on the Samsung. The legacy review package was
disabled for Android user 0, leaving its installation intact. Review and
production now share an application ID. The deploy script checks the
review-only activity alias before replacing an installed build. Static
analysis and all 40 Flutter tests passed.
Both Android release flavors built. APK inspection confirmed the requested
label and ID on both, with the review activity alias absent from production.

### Regimen units, directions and prescribers

New regimens derive the read-only dose unit from the medication's form and
display the appropriate singular or plural for countable forms. New regimens
require a recognised form. Revisions keep the saved unit to preserve the
meaning of their existing quantities. New regimen directions start with the
medication's saved directions. Medication details show the current
directions and prescriber. Both editors have multiline Directions fields.
Prescribed by suggests names from saved current and historical medications
and accepts new names. Suggestions use the current repository's data.
Flutter analysis, all 41 Flutter tests and both Chrome acceptance tests
passed. The updated Android review build installed and launched on the
Samsung phone.

## Settings and startup (2026-11-18)

- The top-right cog opens Settings. Independent weight, temperature and glucose
  units appear above system/light/dark appearance and device capability information.
  Measurement entry is on Today and readings appear in Timeline. The selected
  units apply to new entries and existing readings using canonical storage.
- Preferences are session-scoped in the current builds. A new demo page load
  restores the defaults and creates a fresh fictional repository.
- Cold startup traces the Hj launcher monogram, holds it, and fades the
  white mark and black tile together into the theme background before showing
  the journal. The 4.7-second sequence follows system appearance on first launch.
  Reduced motion skips the animation.
  If the native composition supplies an unlock check, the unlock screen replaces
  the animation and gates the journal until authentication succeeds. Native PIN
  and biometric enrolment and verification are still pending.
- Verified with Flutter analysis and 47 Flutter tests, including Settings,
  canonical weight conversion, logo colours, the lowercase j dot, and fading in both themes,
  reduced-motion startup, and the unlock gate.
- The web release build, both Chrome acceptance tests, the Android review
  release APK, and the unsigned iOS release build passed. Native physical-device
  runtime verification remains pending.

## Body-map artwork v2

Symptom entry uses the v2 front and back SVGs and saves new observations as
v2. Version-aware validation uses the matching silhouette, and region buttons
place markers inside the revised artwork. Both versions are bundled. Existing
v1 observations retain their original coordinates and region labels. Timeline
history displays locations as text. Future graphical history and report
renderers must select the asset by the saved version.

Verification passed for Flutter analysis, all 50 Flutter tests, and both
Chrome demo acceptance tests. Web, Android production and review, and unsigned
iOS release builds completed. All four body-map SVGs in each release bundle
matched their source files byte for byte.

## 2026-11-18 — Encrypted medication history and Timeline symptom detail

This checkpoint supersedes earlier v1-only, text-only symptom history and
Android review package notes. Production personal record entry remains gated.
Android review and production share `com.repasscloud.healthjournal`. Review
starts with fictional process-local data. A full web page load constructs a
fresh volatile fictional repository.

- Drift v2 upgrades the event table through the keyed NativeStore connection.
  The isolated history adapter appends explicit events, supports ad-hoc intake
  and append-only corrections, and decodes versioned catalogue and regimen
  snapshots independently of edits to the parent rows. Duplicate corrections
  are rejected. Parent catalogue and regimen writes for native UI remain open.
- The exported v1 fixture is the migration source of truth. The upgrade
  retains original status, amount/unit, linkage, occurrence information,
  timestamp integers and opaque legacy snapshot text. It derives medication
  id from the existing relationship and copies confirmed taken time into event
  time. Other legacy event times, structured historical snapshot values, notes
  and correction metadata were unavailable. Legacy events can be read. Legacy
  correction support and new original-offset/occurrence capture remain open.
  See [ADR 0005](docs/adr/0005-encrypted-medication-event-upgrade.md).
- Timeline opens a read-only symptom detail with numbered pain locations.
  Each marker uses its saved front/back asset and version. Visible and spoken
  labels give anatomical location, pain type and severity. Widget tests
  exercise all four asset/view combinations at 215 and 520 logical pixels
  with 200% text scaling and verify marker centres against the image bounds.

### Current verification

| Check | Target and outcome |
| --- | --- |
| Formatting and analysis | Flutter 3.47.9 / Dart 3.13.7. Format check passed across 46 Dart files. `flutter analyze` passed. |
| Complete Flutter suite | 55 passed on arm64 macOS, including real SQLite3MultipleCiphers through `NativeStore.openJournalAt` with an injected in-memory key store and an isolated directory. |
| Web release | `flutter build web --release` passed. |
| Browser demo | 2 Playwright tests passed in local headless Chrome against the web release, covering reload reset, tab isolation, no journal in browser storage, and measurement entry/search/reset. |
| Android production release | `flutter build apk --release --flavor production` passed. Local development signing. |
| Android review release | `flutter build apk --release --flavor review -t lib/main_review.dart` passed. APK inspection found the review-only activity alias only in review, the shared ID on both, and minSdk 24 / targetSdk 36. |
| Unsigned iOS release | `flutter build ios --release --no-codesign` passed against the device SDK with Xcode 27.2. Bundle id `com.example.healthjournal.healthJournal`. |

The encrypted host integration test seeded v1 from its export, upgraded it,
appended/read an event, ad-hoc intake and linked correction, edited the parent
rows, checked FKs and scanned the raw DB and present sidecars with WAL active
and after close. It verified historical snapshots, both event and entry time,
and stored-key reuse on reopen. The deliberately blocked table drop proved
exception rollback after rename and copy, preserved v1 records/version/FKs,
and permitted a retry after removing the blocker. Version 99 was rejected
with byte-identical DB and a successful keyed inspection of the original
version and record. Process-interruption recovery and an independent encrypted
recovery snapshot remain untested and pending.

**Emulator/simulator runtime.** No mobile migration probe or APK installation
was run for this checkpoint. The Android emulator disappeared from adb during
the run. The booted iOS simulator was already present and its disposability
was unverified. Earlier cipher/store probe results above remain separate
historical evidence. The current release builds exercise the gated app
composition; the history adapter was exercised by the host integration test.

**Physical acceptance.** No physical installation, signing or provisioning
changes, deployment, commit or push. Hardware key behaviour, effective file
protection and locked-device behaviour remain pending. The previously observed
iPhone registered-device limit remains the last known provisioning blocker.

**First manual action.** Identify a verified disposable emulator or simulator
where the shared app package is absent, then run a target-specific version of
the fictional migration check through the protected directory and secure key
adapter. Keep production entry gated through recovery and hardware acceptance.
Symptom editing, reports, reminders, app lock and portable backup were outside
this checkpoint.

## 2026-11-19 — Android release migration runtime

The Android release probe entry point uses the platform protected-directory
channel and secure installation-key adapter. It was installed only on a
fresh, booted `HJ_Migration_Disposable_20261119` AVD
(`emulator-5562`, API 35, arm64), after checking emulator identity and that
`com.repasscloud.healthjournal` was absent. The probe seeded the exported
fictional Drift v1 SQL, upgraded to v2, verified legacy facts and foreign
keys, appended an explicit ad-hoc administration and correction, and scanned
the encrypted DB and present sidecars with WAL active and after close.
Cold launch reported `PASS_UPGRADE` in PID 4109. A force-stop and second cold
launch reported `PASS_RESTART` in PID 4205 with the original records and
stored installation key. This restart occurred after migration completed.

The host suite also passed all 55 tests, including the deliberately failed
migration rollback/retry and unsupported-version preservation. Formatting
and analysis passed on Flutter 3.47.9 / Dart 3.13.7. The Android production and
fictional review release builds also passed. The web release built and both
Chrome Playwright reset/storage tests passed against it. The unsigned iOS
device release built with Xcode 27.2. The migration APK is separate from the
regular production APK. Logs are in the ignored `build/mobile-checkpoint/` directory.

No installation or probe ran on the connected Samsung. iOS migration runtime,
process death during migration, an independent encrypted recovery snapshot
and physical security acceptance remain open. The production gate is still
in place. No phone action is needed to finish this checkpoint.

## 2026-11-19 — Foundation schema v3 and encrypted recovery

The isolated native opener now writes and validates an encrypted pre-upgrade
snapshot in the app's protected, backup-excluded directory before applying a
supported migration. It leaves the original journal in place if migration
fails and refuses to create a fresh journal over orphaned recovery data.
This is a same-installation recovery point. Portable recovery remains
milestone 3. [ADR 0006](docs/adr/0006-migration-recovery-and-foundation-schema.md)

Drift v3 supports both exported historical versions. It adds schedule rules,
manual measurements, journal notes, symptom tags, audit events, singleton
settings, and nullable catalogue, regimen and symptom metadata. It preserves
legacy facts and does not synthesize unavailable metadata. The isolated
Start Fresh API creates one profile transactionally and preserves it on
retry and reopen. Production does not call it while security acceptance is
open. Record UI integration remains milestone 1.

**Host recovery:** A separate process was killed after migration SQL and
version stamping and before outer commit, in both rollback-journal and WAL
modes. The original v2 schema and records reopened, the published encrypted
snapshot was readable only with the key, and the v2 to v3 retry passed. Tests
also cover v1 to v3, committed WAL snapshot content and independent lifetime,
active sidecar plaintext scans, WAL and SHM cleanup, and SQLite temporary
tables backed by memory. This exercised process termination, not power loss.

**Android runtime:** Release probe passed v1 to v3 on the fresh
`HJ_Foundation_V3_Disposable` Android API 35 arm64 emulator, with
`PASS_UPGRADE` in PID 4161 and `PASS_RESTART` in PID 4246. It exercised
snapshot creation, isolated profile bootstrap, the protected directory,
the platform key store, and reopening fictional data in a new process.
Physical Android acceptance remains open. The attached Samsung already
had the shared production/review package, so it was not replaced or tested
with the migration probe. Credential-change checks require owner participation.

**Release gate:** iOS testing was excluded by request. iOS runtime evidence
and hardware security acceptance remain open before enabling production
Start Fresh or marking milestone 0 complete.

**Checks:** Formatting across 50 Dart files, `flutter analyze`, all 60
Flutter tests, both Android release builds, the web release build and both
Chrome Playwright reload/storage tests passed. Logs are in the ignored
`build/foundation-v3/` directory.

## 2026-11-19 — Milestone 1 independent implementation

- **[#1](https://github.com/repasscloud/health-journal/issues/1) and [#2](https://github.com/repasscloud/health-journal/issues/2).**
  Shared forms respect the bottom system inset. The symptom region selector
  uses aligned, equal-width controls with row and column spacing, adapting
  its column count to available width and text size. A widget test verifies
  the save action is reachable above a simulated Android navigation inset
  and saves a record with a selected region.
- **[#16](https://github.com/repasscloud/health-journal/issues/16).** Isolated
  encrypted adapters now write and reopen medication catalogue revisions,
  effective-dated regimens and rules, explicit administrations, symptoms and
  markers, and measurements. The host test verifies versioned history survives
  reopen and a colliding marker replacement rolls back both current and audit
  writes. These adapters are outside production app composition.
- **[#17](https://github.com/repasscloud/health-journal/issues/17).** The
  fictional regimen editor preserves per-time weekdays. Device-local slots
  skip nonexistent clock times and use the earlier repeated minute. Stable
  civil slot keys support explicit occurrence links and duplicate prevention
  without inferring adherence. Today shows pending and explicitly recorded
  states separately. Event details preserve the original platform timezone
  identifier and UTC offset when available, with a device label fallback.
- **[#18](https://github.com/repasscloud/health-journal/issues/18).** Symptom
  details support audited edits, moving and resizing markers on their original
  asset, onset/end timestamps, severity and structured context. Timeline
  supports inclusive local date filters, 20-event pages and descriptive weekly
  symptom counts. Tests cover moving a v1 marker, historic inspection and
  pagination/date filtering.
- **Schema.** Drift v4 adds administration timezone metadata and encrypted
  audit snapshots. It repairs the generated v3 measurement check that rejected
  all positive values. The exported v3 database is verified through encrypted
  migration and a valid measurement write. [ADR 0007](docs/adr/0007-native-record-facts-and-audit-history.md)

**Checks:** Formatting and analysis passed. All 67 Flutter tests passed.
Web release and both Chrome Playwright storage/reset tests passed. Android
production and fictional review release builds and unsigned iOS device release
built. The iOS build is build evidence only. Logs are under the ignored
`build/milestone-1/final/` directory.

**Android runtime:** On the fresh `HJ_Milestone1_Disposable` API 35 arm64
emulator with the fictional review release, the complete Save symptom button
was above the system navigation area and saved an entry in both gesture and
three-button modes. The three-button layout also showed two aligned region
columns, 12-pixel gaps and 48-pixel button heights at the emulator's 1× density.
Only the disposable emulator was used for installations.

**Remaining acceptance:** Physical Android verification of the save action
is still due. Production end-to-end record integration and supported-device
restart and editing acceptance depend on Milestone 0 enabling Start Fresh
after encrypted storage and credential-protection evidence on Android and iOS.
Physical-device accessibility acceptance remains open. Android review remains
fictional and process-local. Web remains fictional and resets on full reload.

## 2026-11-19 — Physical Android acceptance

Tested a USB-connected Samsung Galaxy A14 5G (SM-A146P, Android API 35,
arm64) using release builds with local development signing. Scratch builds
used separate probe and fictional review app IDs. The existing shared-ID
installation was neither updated nor cleared.

- The encrypted probe upgraded fictional Drift v1 to v4 and reused the
  installation key after a force-stop and independent cold launch. It reopened
  catalogue, regimen, administration/correction, symptom and marker, and
  measurement records. Plain SQLite could not read the database. Active WAL,
  the database and recovery snapshot contained no fictional sentinel plaintext.
- Android reported file-based device encryption, enforcing SELinux, an
  app-owned mode-0700 backup-excluded directory in credential-encrypted
  storage, and one hardware-backed Keystore key for the probe. The wrapping
  key did not require per-use authentication. The probe reopened the database
  after Android reported the screen locked following first unlock. The probe
  also reopened the same records after the owner unlocked the handset again.
  An application access lock is a separate Milestone 2 feature.
- The isolated fictional review saved a symptom in three-button navigation.
  The entire save action ended at y=2183, above the navigation bar starting at
  y=2273. Region controls aligned with equal widths and separate rows. A cold
  restart restored the review fixture. The previous disposable-emulator
  check also passed both navigation modes. A follow-up physical gesture-mode
  run passed with the full button above the bar (y=2276 vs y=2366), successful
  save, and a clean fictional fixture after cold restart. The original
  three-button setting was restored. The temporary review installation was
  removed.

Logs and scratch APKs are under the ignored `build/android-device-acceptance/`
directory. Android credential-change acceptance passed. Android verified a
temporary PIN, and the release probe cold-started and reopened the encrypted
journal with the existing hardware-backed key. The original PIN was restored
and verified. A subsequent cold start reopened the same journal again.
Credential values are excluded from the recorded evidence. The temporary
probe installation was removed and the original Health Journal package and
three-button navigation setting were verified unchanged.
[Physical Android issue evidence](https://github.com/repasscloud/health-journal/issues/3#issuecomment-6998105752)

## 2026-11-19 — Android production composition

Android now runs the shared record UI against the encrypted store after
explicit Start Fresh or reopen of the existing single profile. The platform
gate uses the physical Android storage and credential evidence above plus
host crash-recovery tests. iOS remains gated, and no Apple verification was
run. See [ADR 0008](docs/adr/0008-android-production-composition.md).

The host record test now exercises the UI repository boundary across
encryption, concurrent-write serialization, reopen, history, and failed marker
replacement. Format, analysis and all 67 Flutter tests passed. Web release and
both Chrome demo acceptance checks passed.

On the USB Galaxy A14 5G (Android 15/API 35), a release build using the isolated
`com.repasscloud.healthjournal.devicetest` ID completed explicit Start Fresh,
saved a fictional symptom with a torso marker and displayed it after
force-stop and cold restart. The full Save symptom action ended at y=2183,
above the system navigation bar at y=2273. The same device saved a manual
weight, showed it in Timeline, and saved a symptom title revision with the
original v2 map and edit history still available. Standard production and
review release APKs built with local development signing. The original shared app ID was
excluded from installation and data commands. Physical coverage of each
record, large text, offline lifecycle, and full accessibility remains open.

## 2026-11-19 — Android journal PIN and build verification

Optional PIN enrollment, change and removal use a separately stored Argon2id
verifier and retry state. Android locks on background and after five minutes
without pointer or hardware-key input. Android 13+ disables app-switcher
screenshots and Android 7–12 use a secure window. The demo and review app are
unchanged. [ADR 0009](docs/adr/0009-android-journal-pin.md)

The isolated Galaxy A14 5G release enrolled a fictional PIN, showed the PIN
gate on returning from Home, rejected an incorrect PIN and showed the gate
again after force-stop. A correct PIN reopened the existing measurements and
symptoms. Host tests cover persisted backoff, re-enrollment with a fresh
salt, removal requiring authentication and invalid settings. On the same
handset, the isolated Overview card displayed a blank preview, and the
foreground app showed the PIN gate after five minutes without interaction.
The older Android fallback and biometrics still need device verification.

CI now builds both Android release flavors and checks package identity,
review-only alias, backup exclusion and that production requests no network
permission. Local APKs use development signing. Drift regeneration is
checked for drift from committed generated code.

## 2026-11-19 — Portable backup container core

Implemented and tested the v1 container with Argon2id and AES-256-GCM using
the full header as associated data. Independent Python-generated ciphertext
opens with its file and password alone. Automated cases verify randomized
salt/nonce, wrong-password rejection, header/ciphertext/tag tampering,
truncation, unsupported versions and bounded KDF inputs. The schema-v4
payload uses an allowlist of journal tables. Preview validates rows in an
in-memory database, and authorized replacement uses one transaction. The
host test restores to a distinct installation key, rejects unconfirmed
replacement and preserves both original entries after an injected insert
failure. Device PIN and Keystore contents are excluded.

The Galaxy A14 5G release probe used a disposable package, independent
random installation keys, app-private temporary databases and a fictional
365-measurement file. Creation and write took 919 ms. Inspecting, restoring
into the second database and reopening took 875 ms (28,348-byte archive).
These are end-to-end timings for one sample, including the KDF. The probe
cleaned its temporary files. Production UI, document-provider handoff,
actual Android-to-iOS transfer and restore process-kill tests remain open.
See [ADR 0010](docs/adr/0010-portable-backup-container.md).

## 2026-11-19 — Android reminders, CSV and preferences

- **Reminders.** Android production schedules up to seven days or 64 local
  alarms from opted-in regimens. On the physical Galaxy A14 5G, the contextual
  prompt supported denial and later approval. The test notification posted with
  secret visibility, and a fictional daily regimen scheduled seven alarms.
  They were present again after installing and starting a new release build.
  The app displayed no recorded dose from the notification. Actual timed
  delivery, background reboot/timezone regeneration and iOS remain open.
- **CSV.** The same isolated release saved a fictional file through Android
  Downloads. A standard CSV parser verified catalogue, canonical weight,
  symptom revision and versioned marker data. The app returned to its PIN
  gate from the picker and confirmed the save after unlock. The disposable
  document was removed from the phone. PDF reports and iOS exports remain open.
- **Preferences.** Theme and display units now reopen from the encrypted
  settings table. The host repository test confirms both persist. The web
  still creates a new volatile repository with each load.
- **Verification.** Analysis and all 78 Flutter tests passed. The browser
  acceptance suite passed three runs after the test began waiting for Flutter
  Web's text-editing client before typing. This addresses the earlier CI
  focus failure without changing the reset and isolation assertions.

See [ADR 0011](docs/adr/0011-android-reminders-and-document-output.md).

## Android backup and restore UI

Android can create a password-encrypted backup through the document picker,
authenticate and preview a selected file, and restore it. A populated journal
requires the user to type REPLACE. The backup carries no local PIN credentials.
On the Galaxy A14 5G, the isolated release saved an encrypted file, rejected
an incorrect password, and replaced a two-measurement test journal with the
one-measurement backup. An initial run exposed a read-only platform byte
buffer during cleanup. The app now discards the ciphertext reference, and
replacement passed on the rebuilt release.

The host killed a separate Flutter process after the restore transaction
began replacing rows. The previous encrypted journal reopened and retry
succeeded. The analyzer and all 80 Flutter tests passed. Fresh-install UI
verification on Android is pending handset unlock. See the
[release acceptance checkpoint](docs/release-acceptance.md).

New backups are authenticated by reopening the ciphertext before the app hands
it to the document picker. A regression test verifies that a new backup
password opens only the new file while the prior file still requires its
original password. All 81 Flutter tests passed.

## 20 November 2026 — Fresh restore and device installation

The cleared isolated Android release restored the fictional Downloads
archive from first-run setup and displayed the expected 72.5 kg measurement
and medication schedule. After verification, the legacy review, shared-ID
review and isolated test packages were removed. The standard production
release built from `be0c9fb` was installed and cold-launched to the initial
setup screen. Android listed a single Health Journal package. The APK uses
local development signing.

## Android backup screen follow-up — 2026-11-20

- The create and restore actions have 12 logical pixels of separation (#19).
- Backup and restore opens as a route. Android Back returns to Settings or to
  onboarding, depending on where the flow started. Active backup operations
  block route dismissal (#20).
- The backup creation form masks both password fields initially. Each field has
  its own visibility control, and live feedback shows the 12-character minimum
  and whether the confirmation matches (#21).
- Flutter analysis and all 83 tests passed. An isolated Android release build
  on an API 35 emulator verified the action gap and Android Back from both entry
  points. Widget tests verify password visibility, live validation, and typed
  replacement confirmation.

## Android forgotten PIN reset — 2026-11-20

- The Android unlock screen offers a destructive reset after the user types
  `ERASE` and confirms. Android clears the app's private data. Reopening offers
  Start fresh or Restore existing backup. See [ADR 0012](docs/adr/0012-android-forgotten-pin-reset.md).
- Flutter analysis and all 84 tests passed. A disposable API 35 emulator
  verified cancellation, the confirmed reset, both onboarding choices and
  creation of a fresh journal. Signed production APK built successfully.

## Encrypted migration recovery regression — 2026-11-20

Host analysis and 10 focused migration tests passed. Disposable encrypted
fixtures cover partial staging and stale sidecars, a corrupt published
snapshot, and a deterministic SQLite staging-file creation failure. The
failure preserves the original database and valid recovery snapshot
byte-for-byte. Removing the obstruction allows the migration to complete.
Existing SIGKILL coverage exercises both WAL and rollback-journal modes.

The app validates and atomically publishes an encrypted pre-upgrade copy and
never automatically promotes one over the journal. If startup fails, retain
the journal, sidecars, recovery copy and installation key together. Resolve
the storage problem and retry. A staging path obstruction exercises a real
write failure, but does not reproduce mid-write disk exhaustion or power loss.

## Android reports and exports — 2026-11-20

Android generates a local 30-day PDF with UTC dates, medication plans and
explicit outcomes, correction and symptom revision provenance, versioned
front/back pain maps, and a paginated timeline. Android saves via the
document picker or shares through a read-only grant for a private cache
file. See [ADR 0013](docs/adr/0013-local-pdf-and-android-sharing.md).

Analysis and three focused PDF/CSV tests passed. Poppler verified an
eight-page fictional report and raster marker positions and area size on
v1 front and v2 back artwork. On the isolated API 35 arm64 emulator release,
Android Downloads saved both formats. Poppler and a standard CSV parser
read the saved files, and the Android Print share target displayed the PDF
preview. After force-stop, a cold launch removed the interrupted share copy.
Coverage includes accented Latin text. Additional locales, document
providers, and iOS save/share acceptance remain open.

### Disk exhaustion verification

An opt-in macOS host test fills a newly created 16 MiB disk image so the
SQLite snapshot backup fails with SQLITE_FULL. The encrypted v2 journal
and valid recovery copy survive byte-for-byte, staging and sidecars are
cleaned up, and freeing space allows encrypted migration to v4. Run with
`HJ_TEST_DISK_EXHAUSTION=1 flutter test test/migration_lifecycle_test.dart`.
The full filesystem test passed. Physical power-cut durability was outside
the process-death and storage-failure tests.

## Encrypted record history and Timeline — 2026-11-20

Today resolves the current explicit dose outcome from the correction chain,
independent of database row order. Timeline search and cards use record
type and ID together, so an ID shared by two tables cannot mix their data.

The encrypted host repository reopened catalogue revisions, effective-dated
regimens, a linked administration and correction, symptom metadata and both
v1/v2 marker views, and a manual blood pressure reading. A duplicate
occurrence was rejected and a failed marker write rolled back without
changing the prior revision. DST gap/fold and travel tests verify stable
civil-slot keys and PRN has no schedule. Widget coverage verifies orientation
and pinch-zoom alignment on the historical map, marker accessibility
semantics, and inclusive date filtering and 20-result pagination on 160
fictional entries.

On the isolated Android 15/API 35 arm64 release, an in-place upgrade and
force-stop/relaunch preserved a fictional catalogue revision, a fixed
regimen, an explicit linked skip and taken correction, a symptom and v2
marker, and a 72.5 kg reading. After switching from Australia/Adelaide to
Asia/Tokyo the original entry still displayed Australia/Adelaide and
UTC+10:30. Today showed the linked Skip after travel, and showed Taken
after the explicit correction. Timeline displayed the superseded entry
and the correction separately.

Analysis and all 31 focused records tests passed. All 92 Flutter tests
passed with the optional full-filesystem case enabled, and both Playwright
web reload/isolation checks passed. Physical-device matrix and iOS restart
evidence remain open for records. Symptom/Timeline still needs supported-device
screen-reader acceptance.

Android Settings now opens with **Reports and exports** and explicitly lists
the 30-day PDF and CSV options. A widget regression verifies the entry and
PDF save action are reachable without scrolling at 320 × 640.

## Android portable archive benchmark — 2026-11-20

Source `2f3da1d`, Flutter 3.47.9 / Dart 3.13.7, production release
probe with a separate package ID. On a physical Galaxy A14 5G
(SM-A146P, Android 15/API 35, A146PXXULEZJ3, arm64), five Argon2id v19
derivations took 753, 729, 757, 731 and 726 ms (median 731 ms).
The V1 writer used 32,768 KiB, three iterations, one lane and a 32-byte
key. Timings exclude isolate startup and represent elapsed time.
Configured KDF memory is recorded here. Peak process memory was not measured.
The probe created and flushed a 28,348-byte backup in 1,596 ms and
inspected, restored under a different random key and reopened it in 845 ms.
It used 365 fictional measurements and removed its app-private scratch files.
Probe APK SHA-256 `1d46643f1d75beca4a15858ee123d284c1f945c9b25b9a26aeb6019433983cc9`.

Nine focused host tests passed. They include the independent V1 vector,
both directions of an incorrect password pairing, authentication tampering,
the oversized file cap, every truncated prefix, malformed headers, and a
process interruption during replacement. Existing archive parameters
and format are unchanged. iOS and older or low-memory Android hardware
benchmarks remain open.

## Fictional web browser matrix — 2026-11-20

The Flutter 3.47.9 release web build from `12dd587` ran locally over HTTP on
macOS 27.2.1. Playwright 1.65.1 ran three tests in each channel: Chrome
157.0.8103.79, Edge 157.0.4341.46, Playwright Firefox 159.0 (revision 1572),
and Playwright WebKit 27.2 (revision 2388). All 12 passed. The test changes
were exercised from the same test tree. Release `main.dart.js` SHA-256:
`21056f64a1e7d8546d9085aed7663ce29996f1510804b9ff3c902cbb51d52a20`.

Each channel verified medication and measurement reload reset, independent
tabs, empty local/session storage, no IndexedDB databases or OPFS files,
empty Cache Storage, and unavailable native PIN/biometrics, backup and
notifications. WebKit used a fresh persistent Playwright profile because its
ephemeral context rejected OPFS inspection. Flutter analysis and 29 focused
host tests passed. Installed Safari, physical mobile browsers, PWA
installation, and deployed HTTPS hosting remain outside this run.

## Android Settings erasure — 2026-11-20

Android Settings → Privacy & security offers **Delete all local data**.
With a configured journal PIN, the action uses the existing throttled PIN
verifier after typed confirmation. With the PIN disabled, typed confirmation
is sufficient. The forgotten-PIN recovery keeps its separate erase path.
Both use Android's app data reset and explain that backup, PDF and CSV files
at user-selected destinations remain there.

On the dedicated `HJ_P45_Fictional_20261120` API 35 arm64 emulator
(system build 12960925), the isolated production release accepted a
fictional PIN, rejected deletion with the wrong PIN after typing `ERASE`,
and accepted deletion after the correct PIN and typed confirmation.
Cold launch showed **Start fresh** and **Restore existing backup** without
the former PIN screen. Tested APK SHA-256
`402916d220f9911aae827af9ca250844a256e0b1025cbfaefcb8e5907aa48750`
was built from the code recorded as `122577c`.
Static analysis and four focused PIN/confirmation tests passed.
See [ADR 0012](docs/adr/0012-android-forgotten-pin-reset.md).

## Android reminder recovery — 2026-11-20

The production release built from `e822a2c` (APK SHA-256
`2169186a46f73d7c3bdcb8cfb9265a666e80e4560081e724779fbcd97534a181`)
ran under `com.repasscloud.healthjournal.devicetest` on the isolated
API 35 arm64 emulator `HJ_P45_Fictional_20261120`, build 12960925.

- A fictional daily regimen scheduled seven wake-ups. Changing the
  foreground device zone from Adelaide to Auckland moved the first slot
  from 1795210200000 to 1795201200000 UTC epoch milliseconds. Returning to
  the Adelaide zone and rebooting restored the same seven timestamps
  without opening the journal. The receiver discarded the Auckland plan
  when the emulator restarted in Adelaide.
- With the emulator clock set to the day before the April 2027 Adelaide
  DST change, the wake-ups stayed at 08:00 local time. Consecutive UTC
  instants across the transition were 25 hours apart.
- OS notification revocation followed by app launch cleared all wake-ups
  and the app-private plan. Granting again and resuming rebuilt the
  schedule. Revising the regimen to switch reminders off cleared all seven
  wake-ups and left **No doses recorded**.
- The host analyzer and 12 planner, permission and record tests passed.
  Older Android and physical OEM battery/idle delivery remain open. iOS
  reminders remain outside this implementation.

The plan is bounded, encrypted with an Android Keystore key and replayed
after OS user unlock. See [ADR 0015](docs/adr/0015-android-reminder-reboot.md).

## Android biometric unlock — 2026-11-20

Production now supports optional strong biometrics on Android 11+ with a
journal PIN configured. The opt-in uses the current PIN and an Android
per-use biometric operation. The journal PIN remains available if the
prompt is unavailable, denied or cancelled. See [ADR 0016](docs/adr/0016-android-biometric-unlock.md).

On the isolated API 35 arm64 emulator `HJ_P45_Biometrics_20261120`,
build 12960925, a virtual fingerprint enrolled and enabled journal unlock.
Home/resume and force-stop/relaunch gated the journal. Cancelling the
system prompt left the PIN gate intact, and the journal PIN opened it.
A fresh launch also unlocked with the enrolled virtual fingerprint.
The recents-only API exposed a live journal preview on this emulator.
The production secure window rendered a blank
[Overview card](docs/test_results/android-api35-secure-overview.png)
on the repeated test and now prevents production screenshots and recording.
The final isolated test APK from `adfa06a` had SHA-256
`f6760ce93a9a5227ef2d352f424f06382c290932e47efcdde6d7f48e3c1937ae`.

Static analysis and five focused host tests passed, including persisted PIN
throttling and fallback at 200% text in landscape with keyboard insets.
Hardware enrollment change, biometric lockout, older Android and iOS
acceptance remain open.

## Android compatibility and release acceptance — 2026-11-20

Integrated code `277fbe3` passed Flutter 3.47.9 static analysis, Dart
format and Drift regeneration verification, and all 98 host tests, including the opt-in disk
exhaustion test. The migration and archive cases are listed in
[Android compatibility](docs/android-compatibility.md).

- On the isolated API 35 arm64 emulator `HJ_P45_Fictional_20261120`,
  system build 12960925, the Android release v1 migration probe returned
  `PASS_UPGRADE` and `PASS_RESTART`. It verified the keyed v4 journal,
  encrypted sidecar and v1 recovery snapshot. The isolated package's
  local Backup Manager transport returned `Backup is not allowed`.
  Migration probe APK SHA-256
  `9995cdb5e112ba3c3030599a918abcd753415b43efea4b21fd4044953b9b047b`.
  The first probe invocation used the fixture entities instead of their
  statement strings. The corrected extraction procedure is in the README.
- The same isolated release AVD saved a fictional measurement with
  airplane mode enabled, Wi-Fi and mobile data disabled, 200% font scale,
  landscape rotation and the Android keyboard. It retained the saved
  measurement after force-stop and cold reopen. A process-level network
  trace during that workflow found no IPv4/IPv6 calls.
- The isolated production app exported its fictional CSV to Downloads.
  With no journal PIN configured, typing `ERASE` and confirming removed
  the private journal database and returned to first-run setup. The
  Downloads file had the same SHA-256 before and after reset. The earlier
  reset run separately verified current-PIN authentication.
- The biometric AVD release rejected biometric unlock after its Android
  screen-lock credential was cleared and still opened with the same
  journal PIN. The foreground journal showed its locked screen again after
  five idle minutes. Emulator nonmatching samples did not establish Android
  biometric lockout. A physical authenticator run remains open.

Android production and fictional review release APKs built from the
integrated code and passed manifest inspection. The production APK
declared the contextual notification permission, normal boot and
biometric permissions, and no Internet, exact-alarm or broad storage
permission. Review declared none of those feature permissions.
Production used local development signing. All 12 release web checks passed
again across the four desktop Playwright channels. The rebuilt web JS
SHA-256 matched the earlier browser run.

| Integrated APK from code `277fbe3` | SHA-256 |
| --- | --- |
| Production | `23d901ee0ca8fc215cec89878153d6c0c7405087e8c070ba6ec872b92759e63f` |
| Fictional review | `47b5fb8b6e9a0871d3fe02308f2fc43a2ae82f1ce91349a58c0868bf1c082295` |

See the [release acceptance matrix](docs/release-acceptance.md) and
[technical privacy evidence](docs/technical-privacy.md) for remaining
platform, hardware, transfer and publisher acceptance.

## Offline RxTerms lookup

- Android production and review use the pinned November 2026 NLM RxTerms
  release. The separate read-only SQLite asset includes 20,205 searchable
  products and excludes retired and suppressed records.
- The existing medication editor shows product labels and ingredients, allows
  users to edit prefilled values, and supports manual entry on a miss or lookup
  failure. Ambiguous scalar strengths stay blank. Web demo uses manual entry.
- The catalogue requires no journal schema changes. Import and verification
  commands, data provenance and license are documented in
  [ADR 0014](docs/adr/0014-bundled-rxterms-catalogue.md).

## Physical Android record and symptom-history gate — 2026-11-24

Issues #16 and #18 were checked from source revision
`60e72dc89b08bac8c8e2f3a705f7cdd097e401ab` in
`codex/android-record-history-gate`. The handset was a USB Galaxy A14 5G
(SM-A146P, Android 15/API 35, build A146PXXULEZJ3), targeted by ADB serial
`R9WW30CSG1K`. The existing device-test APK matched the retained RxTerms
test artifact (SHA-256
`12be3510a90072b10c917a3b5b8e56410bdde57e74c454f1874d6331b70bee86`).
Its Today screen showed an empty journal. The normal production package was
outside the device workflow.

Host verification with Flutter 3.47.9 and Dart 3.13.7 passed static analysis
and 23 focused tests. These exercised keyed reopen and ciphertext, atomic
failure rollback, retained medication and regimen snapshots, independent
front/back v1/v2 markers, symptom metadata and edit history, geometry through
orientation and pinch zoom, body-region semantics, and inclusive date
filtering, pagination and descriptive weekly counts using 160 fictional
entries. A parallel full-suite run reported 100 passed, one opt-in skip and
two process-death failures while the release build was active.
The serial full-suite rerun passed all 102 enabled tests, with one opt-in
disk-exhaustion test skipped. Both previously failing process-death cases
passed on the serial run.

The production-flavor release used
`ORG_GRADLE_PROJECT_healthJournalDeviceTest=true` with the normal Dart entry
point. APK manifest inspection confirmed `com.repasscloud.healthjournal.devicetest`
before installation. APK SHA-256
`5dc23d49a63bfe5fbf45d99f9f7f051521155f0b00ec4cdcaf899e4388e0b0f6`.
The source matched the base revision. Local tracked changes are acceptance
documentation only.

- **Hardware, #16.** With airplane mode on and Wi-Fi and mobile data off,
  created a fictional catalogue tablet and a daily 08:00 one-tablet regimen.
  Dose history remained empty until explicitly confirming a linked Skip.
  Revised the regimen to two tablets and corrected the Skip to Taken with
  a reason. After force-stop and cold launch, the one-tablet original and
  corrected entries, the linked 08:00 occurrence, original local time and
  superseded status were preserved. Renamed the catalogue item and cold
  launched again. Catalogue history showed both names, and the corrected
  administration still displayed the original name and amount. The manual
  71.4 kg measurement reopened unchanged.
- **Hardware, #18.** At Android font scale 2.0, used the body-region buttons
  to save a front torso marker (aching, 5/10) and back left-arm marker (sharp,
  8/10), then edited the symptom title and notes and moved the front marker
  to the head with a 9% radius. After offline cold launch, both current v2
  marker descriptions and the original symptom and markers were present in
  Edit history. The back marker label was identical across both revisions.
  In landscape, the front heading and marker label retained v2, Head, type,
  severity and the 9% radius. Timeline returned no matches for November 23
  and displayed the November 24 records when cleared. An inclusive November
  24 filter showed one symptom entry and the recorded 5–8/10 severity
  range. The Measurements filter used 23 readings, including 22 entered
  through the release form by ADB (81.01–81.22 kg). The first 20 ended at
  81.03 kg. Show more events exposed 81.02 kg, 81.01 kg and the original
  71.4 kg reading.
- **Host only.** Exact normalized coordinates and area geometry, pointer
  alignment through rotation and editor pinch zoom, historical v1 rendering,
  full rich-field validation and persistence, and failed related-write
  rollback. Android's secure window blocks pixel capture and the ADB UI
  harness used single-touch input. Physical pixel alignment, pinch zoom
  and a full TalkBack pass remain unverified.


Restored and verified the original airplane-mode, Wi-Fi, mobile-data,
rotation and font-scale settings. No accessibility service changes were
made. No product defect requiring a code or test change was found in the
completed checks. The isolated installation retains the fictional fixture.

## Physical Android report, backup, restore and deletion gate — 2026-11-24

Issues #8–#11 were checked in the `health-journal-android-gate` worktree
on branch `codex/android-record-history-gate`, from revision
`60e72dc89b08bac8c8e2f3a705f7cdd097e401ab`. The production release
used the normal entry point and
`ORG_GRADLE_PROJECT_healthJournalDeviceTest=true`. Before installing,
`aapt2 dump packagename` confirmed
`com.repasscloud.healthjournal.devicetest`. The APK SHA-256 was
`5dc23d49a63bfe5fbf45d99f9f7f051521155f0b00ec4cdcaf899e4388e0b0f6`.
The pulled prior fixture APK had the same hash. The USB handset was
a Galaxy A14 5G (SM-A146P, Android 15/API 35, A146PXXULEZJ3, serial
`R9WW30CSG1K`). All ADB device commands were serial-targeted. Local
tracked edits are acceptance documentation. The original checkout and
normal production package were left outside the device workflow.

**#8, Android DocumentsUI and exported bytes.** Saved PDF and CSV through
the Android document picker to the dedicated `Download/HJ-Export-Gate`
folder. Poppler extracted and rendered all four A4 pages. The UTC range
was October 26 through November 24. The PDF showed dated entries, page
headers and numbering, both regimen amounts, original one-tablet dose
facts, the superseded Skip and linked Taken correction. The symptom
history showed current and previous versions with the v2 front head
area, earlier v2 front torso point and unchanged v2 back left-arm point.
Locations and area agreed with the saved CSV coordinates. The CSV
parsed as 19 columns, preserved embedded newlines and weekday commas,
canonical kg and tablet units, distinct UTC occurrence and recording
times, and the original Adelaide zone and +630-minute offset.
Host tests covered quote doubling and exact raster geometry of saved
v1 and v2 markers. Hardware used v2 only.

The native share sheet handed the report to Android Print. Save as PDF
and Samsung's local folder picker wrote a separate copy under
`Download/HJ-Export-Gate/Share`. Poppler read all four Letter pages.
Extracted text differed from the original only in generation time, and
the rendered map page retained its markers. After the handoff and after
cold launch, Android listed no outstanding grants for the release report
provider. Direct cache-file removal remains unverified because Android
rejects `run-as` for this non-debuggable release and the build does not
report cache file deletion. Restored the USB stay-awake setting to its
original value of `0`.

**#9 and #11, two backup passwords.** Saved two 8,937-byte archives of
the same baseline through DocumentsUI. The archive headers had different
salts and nonces. Both specified Argon2id at 32,768 KiB, three iterations
and one lane. On the handset, each rejected the other's password and
opened with its own. Both authenticated previews showed November 24,
two catalogue items, two dose records, one symptom and 23 measurements.
The catalogue count includes the retained RxTerms lookup sample with no
linked dose. Earlier physical KDF timings remain in the backup probe
evidence. Malformed, oversized, truncated and tampered archives were
covered on host.

**#10, populated replacement.** Entered a fictional 86.43 kg reading,
cancelled an authenticated replacement and tried the other archive's
password. A force-stop and cold launch showed all 24 measurements and
the new reading. The Replace journal button was disabled until entering
`REPLACE`. After successful replacement and another cold launch, the
reading was absent and the baseline had 23 measurements again. A fresh
CSV export after replacement was byte-identical to the original,
including medication and symptom revisions and both views of the map.

**#10 and #11, Settings erasure and first-run restore.** Configured a
fictional journal PIN and confirmed it gated cold launch. Cancelled the
typed erase dialog, then separately confirmed `ERASE` with a wrong PIN.
After each attempt, the PIN still gated cold launch and the baseline
reopened. The correct PIN plus `ERASE` closed the disposable process
and returned both first-run choices. Recalculated SHA-256 for the
original PDF, CSV and both backups before and after erasure. All four
files were byte-identical. Restored through first run with one archive
and its own password. Cold launch reopened the baseline without the
prior journal PIN, and the newly exported CSV was byte-identical to
the original. The two archives had been made before PIN enrollment.
The host payload allowlist test rejects injected credentials, and the
earlier physical backup probe compared distinct installation keys.
The production release does not expose its Keystore values, so this
run did not directly compare key bytes across the reset.

**Interruption coverage.** The focused host run injected a failed
replacement write and killed a child process after replacement writes
inside the restore transaction. Reopening preserved the original
encrypted journal and retry succeeded. The existing Android backup
probe covers password-only round trip, distinct keys and KDF timing.
It has no deterministic pause inside the replacement transaction. The
physical checks used cold launches after cancellation, failure and
successful commit. Mid-transaction Android process death remains open.

**Host verification and disposition.** Flutter 3.47.9 and Dart 3.13.7
passed `flutter analyze` and all 21 enabled focused tests. An initial
full run timed out in two process-death tests. The first serial rerun
timed out in three process-death tests while the host was under heavy
load. A second serial rerun using
`flutter test --no-pub --concurrency=1 --reporter expanded` passed all
102 enabled tests, including restore interruption and both migration
journal modes. The opt-in disk-exhaustion test was skipped.
The verified device workflows required no product code changes. Local
copies of the fixture's exports and host logs are in the ignored
`build/android-export-gate/` directory. The handset retains the restored
fictional fixture and its separately saved exports.

## Android publication preparation — 2026-11-30

A Galaxy A14 5G (SM-A146P, Android 15/API 35, build
AP3A.240905.015.A2.A146PXXULEZJ3) exercised a production release APK
with a separate `com.repasscloud.healthjournal.acceptance` package and
fictional records. Start Fresh, a 73.42 kg measurement (including force-stop
and cold reopen), a new medication and tablet-form edit, an as-needed
regimen with no automatic dose, and an explicitly skipped dose passed.
Android Downloads accepted a PDF, and the pulled PDF contained the fictional
medication, skipped dose, weight, and separate unconfirmed regimen.
The app's Settings privacy page opened on the device.

The publisher is RePass Cloud Pty Ltd. See the standalone
[Health Journal Privacy Policy](docs/health-journal-privacy-policy.md) and
[Google Play submission draft](docs/android-play-submission.md). The
dedicated public policy page is pending publication. A Health Journal upload
key was generated outside the repository and used for the production
1.0.0+2 bundle. The bundle targets API 36, supports minimum API 24, and
uses `com.repasscloud.healthjournal`. Bundle manifest inspection found no
Internet permission and found Android Backup disabled. Bundletool showed
16 KiB ZIP alignment, and native ELF load segments aligned to at least
16 KiB. The physical phone uses 4 KiB pages, so the alignment check is
artifact evidence.

Two distinct v2 markers saved and reopened together after installing the
final isolated APK. The device exposed a form validation gap when the title
field was blank and had scrolled out of the widget tree. The form now checks
the title controller on submit and gives specific feedback. A regression
widget test and a physical retry with the final APK passed.

Two archives exported through Android Downloads independently accepted their
own passwords and rejected the other archive's password. Both successful
previews showed the saved symptom and were cancelled before replacement.
The final APK reopened the original symptom, dose and measurement.

Flutter analysis and all 104 tests passed, including the disk-exhaustion
case. Final isolated APK SHA-256:
`4630dbb480b4b80c652ac4baaf8820b31bb12bada6111920a102c6bcc49ce18e`.
Signed production AAB SHA-256:
`9efff2c72ba7875f87f4b0c2bffa7464f8c7e883cb62f9a39aba0f8a2accc016`.
The bundle includes working-tree changes based on `60e72dc`. Its signature,
checksum, manifest, 16 KiB bundle alignment and packaged catalogue checksum
were verified locally. Google Play upload, installed Play build acceptance,
and the remaining hardware matrix are open.

## Release tooling checkpoint (30 November 2026)

Builds, deploys and releases now use `frk` from flutter-release-kit
([ADR 0017](docs/adr/0017-local-release-toolkit.md), [Android release](docs/android-release.md)).
Signing settings moved out of the repository to
`~/.config/flutter-release/health-journal/android-signing.env` (mode 600), and
the upload certificate is pinned in `release.yaml`.

Checks run in a scratch copy of the repository:
- `frk release v1.0.0 android --skip-checks` produced a production `.aab` with
  these properties:
  - its signer matched the pinned upload key (SHA-256 `B4:7A:…:98:8E`);
  - its manifest package was `com.repasscloud.healthjournal`;
  - `SHA256SUMS` verified;
  - it created the release commit and tag.
- `v0.9.0` was rejected as lower than the pubspec version.
- `frk build --deploy` installed and launched:
  - the review build on an Android emulator;
  - the debug build on an iOS simulator.

`v1.0.0` (commit `3787622`) was tagged on 30 November 2026. Google Play
upload and Play-build acceptance are still open.

## 1.0.1 remediation (10 December 2026)

An end-to-end audit of v1.0.0 found defects to fix before a Play production
rollout. Each fix is its own pull request, chained in this order. PRs
#37 and #38 are merged; #39 onwards were open when this was written.

| PR | Change |
|---|---|
| #37 | A Keystore error no longer erases the journal key; specific "Journal unavailable" causes with retry and confirmed erase (ADR 0018) |
| #38 | Stopped, paused and not-yet-started medications produce no reminders or Today entries |
| #39 | Reminders survive manual clock changes and app updates (ADR 0015 amended) |
| #40 | Doses in a daylight-saving gap move forward instead of disappearing (ADR 0007 amended) |
| #41 | Saved backups and exports are truncated and read back byte-for-byte |
| #42 | About page: version, not-medical-advice statement, urgent-care guidance, licences |
| #43 | Google Play gates: 16 KB alignment, target API 36, `.aab` catalogue check |
| #44 | Regimens for "Other" forms; specific regimen error messages |
| #45 | Test: restore into a populated journal replaces every table |
| #46 | PDF in local time with UTC offset, readable labels, ongoing symptoms |
| #47 | CSV byte-order mark and missing fields; dated export file names |
| #48 | One unreadable row no longer stops the journal opening (ADR 0019) |
| #49 | Readable marker numbers in dark theme; announced form errors |
| #50 | Today refreshes over time; timeline cards link to medications |
| #51 | Schema v4 and golden v4 backup fixtures |
| #52 | Export progress and disabled buttons while busy |
| #53 | PIN retry waits resist clock changes; countdown (ADR 0012 amended) |
| #54 | Web demo Content Security Policy; readable demo names |

Verified on the development Mac (10 December 2026): `flutter analyze` clean,
146 Dart tests passing (the opt-in disk-exhaustion test skipped), 9 Kotlin
JVM tests, Python catalogue and release-check tests, and the 4 Chrome
browser tests. A locally built production APK and AAB (debug-signed, never
installed) target and compile against API 36, and every native library is
16 KB or 64 KB aligned.

Not yet verified on a device (use the isolated `.devicetest` ID or an
emulator, never an installation holding personal records):
- a forced Keystore error shows the recoverable screen;
- reminders after setting the clock and after an app update;
- overwriting a larger backup in Files or Drive, then restoring it;
- PIN waits after changing the clock;
- TalkBack on the new notices and error messages.

Left for owner decisions: snapshot retention and a pre-restore recovery
point (ADR 0006 leaves retention open), closing legacy v1/v2 regimens, and
serving CanvasKit from the demo host instead of `www.gstatic.com`.

## 1.0.1 device gate (11 December 2026)

Source `9f10aff` (main with all 1.0.1 fixes, PRs #37–#54). The device-test release
APK `com.repasscloud.healthjournal.devicetest` was checked with `aapt2`
before installation. It was signed with the debug key and had SHA-256
`7869020e5748b3db1b11b5de8108c113920d75b0a30f21b6f68c2ccd72787ad4`.
All records were fictional. The installed production package was not
touched.

**Galaxy A14 5G (SM-A146P, Android 15/API 35, serial `R9WW30CSG1K`)**

| Check | Result |
|---|---|
| Reminders after an app update | A daily 08:00 regimen scheduled seven alarms, 12–18 December. `adb install -r` over the running app started the process without opening the journal, and all seven alarms were present afterwards. Pass. |
| Reminders after a manual clock change | With automatic time off, the clock moved +1 h, then +1 h again, then −2 h. The same seven alarms remained after each change. Automatic time was restored afterwards, and the phone clock matched the host. Pass. |
| PIN waits after clock changes | Wrong PINs raised the wait to 61 s, with a countdown and Unlock disabled. Moving the clock +1 h did not skip the wait: it read 52 → 46 → 37 s. Moving it −2 h did not extend the wait: 25 → 17 → 8 s, then it ended. The correct PIN then unlocked. Pass. |
| Overwriting a larger backup, then restoring | A 300,000-byte placeholder `.healthbak` in Downloads was replaced through DocumentsUI's "Replace file?" prompt. The resulting file was 1,271 bytes with an `HJBAK` header, and the app reported "Backup saved to the chosen location and checked." Restoring it showed an authenticated preview and needed typed `REPLACE`. After the restore the journal reopened, and the seven reminder alarms were rebuilt. Pass. |
| Recoverable Keystore error | Used a debug build from the same source over the device-test install (same key, data kept), so the stored key entry could be altered with `run-as`. With the stopped app's wrapped database key corrupted, launch showed "Journal unavailable" with Try again and Erase and start over. The key entry and `journal.db` were not deleted. After stopping the app, putting the entry back and relaunching, the same journal opened. Erase and start over then returned to first run, where Restore existing backup restored the journal, and it survived a cold launch. Pass. |
| TalkBack on the new notices and errors | Partly checked. Every new error and notice is wrapped in a live region (`Semantics(liveRegion: true)`), and widget tests cover the announcements. Samsung TalkBack was then turned on over adb. It ran on the phone, but the spoken text can't be verified automatically: Samsung TTS obfuscates text in logcat, Google TTS logs none, and TalkBack only prints utterances when speech fails. `uiautomator events` showed subtree content changes but not the live-region text. TalkBack and the TTS default were turned back off. A human listen is still open. |

Method notes. Android caches SharedPreferences in memory, so editing the
key entry while the app is running is overwritten by the app's next
preference write. The in-app Try again was therefore not exercised against
a restored entry; relaunching was. The release recovery copy says
"secure storage did not respond" even for a permanently corrupted
entry. That copy is accurate for a transient error but does not fit a
corrupted entry.

**Emulator smoke on older Android.** Each of these was a fresh disposable
Google APIs arm64 AVD (`HJ_v101_API24/28/30/33`) running the same release
APK:

| API | Start fresh, record, cold reopen | PIN: background, cold start, unlock | FLAG_SECURE | Backup save and check | Restore preview | PDF save, readable text | Other |
|---|---|---|---|---|---|---|---|
| 24 (7.0) | Pass | Pass | Pass | Pass | Pass, plus full `REPLACE` and cold reopen | Pass | — |
| 28 (9) | Pass | Pass | Pass | Pass | Pass | Pass | — |
| 30 (11) | Pass | Pass | Pass | Pass | Pass | Pass | — |
| 33 (13) | Pass | Pass | Pass | Pass | Pass | Pass | Runtime notification prompt granted. Seven 08:00 alarms. Test notification `vis=SECRET` with generic text. |

The API 24 and API 30 DocumentsUI ignored some `adb` taps, so files were
selected with D-pad and Enter there. That is a limit of the test harness,
not of the app.

**Findings for follow-up (not regressions):**
- Turning on Local reminders in a regimen does not request notification
  permission or warn when notifications are off. Reminders stay silent
  until the user visits Settings → Reminders.
- Counts are not singular when there is one item: "1 medications" and
  "1 measurements" in the restore preview, and "1 Measurements" on Today.
- On API 24, logcat warns that the app has opted out of Impeller and that
  the opt-out will be removed. No opt-out is set in the Android project.
  Investigate before a Flutter upgrade.

## v1.0.1 signed release (12 December 2026)

**Status: Android 1.0.1 is built, signed and verified locally, ready for upload
to Google Play.** The release commit and tag exist only on the release machine.

| Item | Value |
| --- | --- |
| Version | 1.0.1+9 (versionCode 9), tag `v1.0.1` on commit `435de16` (`release v1.0.1`, parent `fbc6df5`) |
| Artifact | `dist/v1.0.1/health-journal-1.0.1+9.aab` |
| SHA-256 | `8b9a490acdd94954b53ff9e207f0d702c09e2713705d912df19ee47506131812` |
| Signer | CN=Health Journal Upload; SHA-256 `B4:7A:C7:71:…:AA:98:8E`, the pinned upload certificate |
| Built | `frk release v1.0.1 android`, Flutter 3.47.9: analyze, then 151 tests passed (1 opt-in skip) |

Bundle checks on the AAB:

- `tool/android_release_check.py` passed: 16 KB native alignment and the bundled catalogue.
- `SHA256SUMS` verifies.
- The base manifest has package `com.repasscloud.healthjournal`, minSdk 24, targetSdk 36
  and `allowBackup="false"`. The only permissions are POST_NOTIFICATIONS,
  RECEIVE_BOOT_COMPLETED and USE_BIOMETRIC. INTERNET is absent.

Play-equivalent install on the Galaxy A14 (Android 15):

- bundletool 1.18.3 built the device split APKs from the signed AAB with the upload key.
- The installed 1.0.0 build 7 was removed first. It was a local sideload signed with a
  different certificate (`9428622f…`), so it could not be upgraded in place. A Play
  install is unaffected.
- 1.0.1 build 9 was installed as `com.repasscloud.healthjournal`, and its signer was
  read back from the device as `b47ac771…988e`.

Smoke test on that install, with fictional data only:

| Check | Result |
| --- | --- |
| Start fresh, record a measurement, cold reopen | Pass |
| PIN set; gate after background and after cold start; unlock | Pass |
| FLAG_SECURE | Pass. The window flags include 0x2000, and a screen capture is 99.6% black. |
| Portable backup saved through DocumentsUI and read back | Pass |
| Restore preview | Pass. It shows "1 measurement", so the singular fix (#62) is in the release. |
| 30-day PDF saved and text-extracted | Pass. It contains the measurement and its local time. |
| Notification permission prompt and test reminder | Pass. Channel `journal_reminders_v1`, visibility SECRET, text "Test reminder". |

### Overnight work (11–12 December 2026)

**Merged:**

| PR | Change |
| --- | --- |
| #60 | 1.0.1 device gate and older-Android evidence |
| #61 | The regimen form asks for notification permission |
| #62 | Singular counts |
| #64 | Accurate copy for an unreadable stored key (ADR 0018 amended) |
| #65 | API 24–28 Impeller note, TalkBack status, recaptured store screenshots |
| #66 | Dated 1.0.0 and 1.0.1 changelog sections |

Each PR passed CI and a clean Codex review before merging. #65 needed one CI re-run
after a Gradle plugin-portal download failure.

**Issues:**

- #3, #5–#11, #16 and #18 are closed: their Android scope is done.
- Their remaining iOS criteria moved to #63.
- #12–#15 stay open for the Play upload, iOS and the TalkBack listen.

### What the owner still needs to do

1. Push the release: `git push origin main v1.0.1`. Then merge the evidence PR
   that adds this section; it is based on the pre-release `main`.
2. Play Console → App content: Health apps declaration, Data safety (no data
   collected or shared), content rating, target audience, and the privacy
   policy URL. See `docs/android-play-submission.md`.
3. Upload `health-journal-1.0.1+9.aab` to Internal testing, then install it from Play
   on a phone.
4. A personal developer account must also run closed testing (12 testers for
   14 days) before production access (flutter-release-kit RELEASING.md 6.2).
5. Upload `docs/google-play-assets/health-journal-preview.mp4` and its SRT to
   YouTube, then paste the URL into the store listing.
6. Listen with TalkBack to the new notices and errors (ACCESS-01): the regimen
   reminder warning, the PIN countdown and the unreadable-entries notice.

