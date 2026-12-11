# Release acceptance checkpoint

Updated 30 November 2026. See implementation status for the 30 November
physical Samsung run under the separate acceptance package. Earlier evidence follows. Physical Android checks used the USB Samsung Galaxy A14
5G (SM-A146P, Android 15/API 35) and app ID
`com.repasscloud.healthjournal.devicetest`. The physical probe and release
UI data were fictional. Standard production and review APKs were built
separately. iOS runtime and changes were outside this Android, web and host run. Methods and outcomes are in
[IMPLEMENTATION_STATUS.md](../IMPLEMENTATION_STATUS.md).

| Test | Evidence | Remaining |
| --- | --- | --- |
| DEMO-01 | Chrome, Edge, Playwright Firefox and WebKit release automation restored the fixture after medication and measurement edits. | Installed Safari and physical mobile browsers. Isolated Chrome for Android 124.0.6367.219 rendered a blank page and logged a WebGL framebuffer error with the stock emulator GPU path. |
| DEMO-02 | All four browser automation channels opened an independent second tab. | Physical mobile browsers. |
| DEMO-03 | All four browser automation channels found empty local/session storage, IndexedDB, OPFS and Cache Storage after the edit. | Physical mobile browsers. |
| DEMO-04 | The current build has no offline app-shell service worker. | Optional offline demonstration. |
| DEMO-05 | All four browser automation channels displayed that PIN/biometrics, encrypted backup and notifications were unavailable. | Physical mobile browsers. |
| CORE-01 | Android release created a catalogue and regimen. Host tests reopen catalogue revisions and historical snapshots. | Full hardware edit, correction and restart matrix. |
| CORE-02 | Host tests preserve historical regimen and dose facts after revision and restart. Android saved a revised regimen. | Complete physical dosing/correction workflow. |
| CORE-03 | Domain and widget tests cover PRN as unscheduled. Android reminder planner excludes PRN. The Galaxy A14 saved an as-needed regimen without a dose outcome, then recorded an explicit skip that survived reopening. | Covered on Android API 35. |
| CORE-04 | Prior physical Android permission denial/grant and a secret test notification passed. API 35 emulator revoked/regranted permission, removed alarms on opt-out, and left no dose outcome. | Physical OEM battery/idle delivery, notification-tap walkthrough and iOS. |
| CORE-05 | Host DST gap/fold tests passed. The API 35 emulator rebuilt wake-ups on Adelaide-to-Auckland travel, replayed the same seven after reboot in Adelaide, and scheduled 08:00 wall time across a 25-hour DST fold. | Physical Android OEM reboot/clock handling and iOS. |
| MAP-01 | Android marker survived restart. Host widgets verify saved positions across viewport sizes. | Hardware rotation/zoom and PDF rendering. |
| MAP-02 | Domain/widget tests reject out-of-silhouette markers. All six region controls were exercised. | Screen-reader runs. |
| MAP-03 | Host round-trip tests and physical symptom entry cover markers, severity, type and preserved coordinates. Two distinct v2 regions reopened on Galaxy A14. | Physical marker movement, area round trip and independent severity and type changes. |
| MAP-04 | Host widgets render both saved asset versions. The physical app saved a v2 marker. | Full historical map check on hardware. |
| SECURITY-01 | Earlier physical Android release probe proved keyed reopen, unreadable raw files and encrypted sidecars and snapshot. The API 35 release migration probe repeated those checks for v1→v4 and restart. | Physical iOS and earlier Android versions. |
| SECURITY-02 | Earlier physical Android PIN passed background, relaunch and idle. API 35 emulator rechecked background/relaunch, re-locked after five idle minutes and showed a blank Overview card after secure-window hardening. | Earlier Android runtime and physical iOS. |
| SECURITY-03 | Host PIN throttling passed. API 35 emulator enrolled a virtual fingerprint, denied unlock on cancellation and after clearing the device credential, and used the journal PIN to recover. | OS biometric lockout, adding a second fingerprint, physical Android biometrics and physical iOS. |
| BACKUP-01 | Android restored a password-only file into a distinct key in the release probe. | iOS to Android physical transfer. |
| BACKUP-02 | Local Android archives open with file and password. | Android to iOS physical transfer. |
| BACKUP-03 | Host authenticated tamper, wrong password, malformed and oversized headers, and every truncated prefix pass. Android release rejected a wrong password. Physical Android KDF results and artifact hash are in implementation status. | Low-memory Android and physical iOS coverage. |
| BACKUP-04 | Typed confirmation and failed-write rollback passed on host. The Galaxy A14 5G preserved the live journal after cancellation and wrong password, then replaced it with an explicitly confirmed baseline. | Additional Android providers and physical iOS cancellation and replacement. |
| BACKUP-05 | Host Flutter child was killed after deleting and inserting inside a restore transaction. The original reopened and retry passed. | Physical process interruption and replacement-device matrix. |
| BACKUP-06 | Host tests and Galaxy A14 5G document-picker round trips verified each original password and both rejected cross-pairings for two archives of the same journal. Both physical runs cancelled at replacement preview. | Covered on Android API 35. |
| BACKUP-07 | Host v4 payload allowlist and authenticated injected-credential rejection passed. The physical Android backup probe restored into a different installation key. | Physical transfer with biometric and PIN enrollment on the source and fresh opt-in on destination. |
| EXPORT-01 | Local 30-day PDF shipped in #25. The Galaxy A14 5G exported a readable four-page report with historical records and v2 pain markers, and native share handed it to Android Print for a readable local copy. A PDF saved to Downloads showed the skipped dose, measurement and distinct unconfirmed regimen. Host tests cover pagination, content and v1/v2 marker geometry. | Physical v1 output, direct release-cache file cleanup, additional providers and iOS. |
| EXPORT-02 | Android Downloads export parsed correctly, including multiline and comma fields, timestamp metadata, revisions and canonical units. Host tests cover escaping and quote doubling, time zones, revision links and canonical units. | iOS document handoff and additional locales. |
| ACCESS-01 | Host widgets cover body-region alternatives, narrow/landscape, 200% text, keyboard insets and PIN fallback. Earlier physical Android symptom save passed both navigation modes. | Complete physical TalkBack, VoiceOver and supported-OS matrix. |
| PRIVACY-01 | The APK has no Internet permission. API 35 emulator saved a fictional measurement with airplane mode, Wi-Fi and mobile data off, landscape and 200% font scaling. Cold reopen retained the measurement. | Complete physical airplane-mode, process death and lifecycle matrix. |
| PRIVACY-02 | Inspected the APK permission and backup configuration, the dependency tree and the Chrome release request trace. See [technical privacy](technical-privacy.md). | OEM transfer on second device, broader runtime capture and publisher store disclosures. |


See the [Android compatibility matrix](android-compatibility.md) for the
supported live journal and archive versions. The desktop browser evidence
comes from a local static server. Physical mobile browser and deployed
HTTPS/PWA installation remain open. The new publisher upload key signed and verified the local Android bundle.
Public policy hosting, store assets, Play track testing and production
submission remain open. See the [Play submission draft](android-play-submission.md).

## Android records and symptom history — 24 November 2026

The isolated production release from
`60e72dc89b08bac8c8e2f3a705f7cdd097e401ab` ran on the USB Galaxy A14 5G
(SM-A146P, Android 15/API 35, A146PXXULEZJ3). The APK used the device-test
override and verified application ID `com.repasscloud.healthjournal.devicetest`.
SHA-256 `5dc23d49a63bfe5fbf45d99f9f7f051521155f0b00ec4cdcaf899e4388e0b0f6`.
The source had no local application changes. All records entered were fictional.

| Criterion | Hardware evidence | Automated evidence and remaining checks |
|---|---|---|
| CORE-01, CORE-02 / #16 | Created, renamed and reopened the catalogue item. The initial daily regimen created no administration. A confirmed linked Skip, revised regimen, and Taken correction survived offline force-stop and cold launch. Both dose entries, original linked time, amount, medication name and correction reason were inspectable. The manual measurement also survived. | Host keyed reopen, immutable regimen snapshots, failed related-write rollback, and encryption readiness tests passed. This run upgraded an empty device-test journal. Populated hardware upgrade and the broader supported-device matrix remain open. |
| MAP-01, MAP-03 / #16 and #18 | Created two markers, edited symptom title and notes, moved and resized only the front marker, and reopened current and prior revisions offline. Both v2 views, the region change, 9% radius, severity and type were inspectable after restart. | Host tests asserted exact coordinates and area, preserved the unrelated marker and verified orientation and editor pinch alignment. Secure-window rendering prevents pixel capture, and the single-touch ADB harness did not establish hardware pinch alignment. PDF evidence belongs to the report gate. |
| MAP-04 / #18 | Both saved marker views reported v2. | Historical v1 selection and rendering passed in host tests. No legacy fixture was loaded on this phone. |
| ACCESS-01 / #18 | Created and edited the symptom at Android font scale 2.0 and used front/back body-region controls. | Widget semantics and large-text layout passed. Full TalkBack and broader device acceptance remain open. |
| Timeline / #18 | Excluded the fixture with the November 23 filter and included it with November 24. The symptom filter showed the recorded severity range. With 23 fictional measurements, Show more events exposed the three older readings after the first 20. | The 160-entry fixture verified inclusive filtering, page boundaries, and descriptive weekly counts in the shared UI on host. Rich symptom metadata persistence and validation passed on host. |

Static analysis and 23 focused tests passed. The full suite passed serially
with 102 passed and one opt-in skip after an initial parallel run failed
two process-death cases during the build. The detailed steps and result
are in [implementation status](../IMPLEMENTATION_STATUS.md#physical-android-record-and-symptom-history-gate--2026-11-24).
Issues #16 and #18 remain open for outstanding hardware and cross-platform
criteria.

## Android exports, portable backup, restore and deletion — 24 November 2026

The Galaxy A14 5G (SM-A146P, Android 15/API 35, A146PXXULEZJ3) ran
production flavor from `60e72dc89b08bac8c8e2f3a705f7cdd097e401ab`.
The verified device-test package was `com.repasscloud.healthjournal.devicetest`.
APK SHA-256 `5dc23d49a63bfe5fbf45d99f9f7f051521155f0b00ec4cdcaf899e4388e0b0f6`.
The application source matched the revision. Local changes are acceptance
documentation only. See the [implementation status](../IMPLEMENTATION_STATUS.md#physical-android-report-backup-restore-and-deletion-gate--2026-11-24)
for fixture, methods and test details.

| Issue and criterion | Physical Android evidence | Host coverage and open criteria |
|---|---|---|
| #8 / EXPORT-01, EXPORT-02 | DocumentsUI saved a four-page A4 PDF and a parseable CSV in a dedicated Downloads folder. All PDF pages were rendered and inspected. UTC dates, historical medication and symptom context, current and prior v2 front/back markers, CSV units and original timestamp metadata were verified. Android Print saved a second readable four-page copy locally via the share sheet. No provider grants remained after cold launch. | Direct cache file removal could not be observed in the non-debuggable release. Host report raster assertions cover precise saved v1 and v2 positions. Host CSV fixtures cover quotes, commas and multiline escaping. Physical v1 report output remains open. |
| #9 / BACKUP-03 | Both exported archives authenticated only with their own password. Preview date and record counts agreed with the baseline. Header salts and nonces differed. | Format and bounds, authenticated tamper, malformed archive and truncation coverage on host. Earlier Galaxy release probe covered Argon2id timing. Other supported devices remain open. |
| #10 / BACKUP-04, BACKUP-05 | Cancelling replacement and submitting the wrong password preserved the additional 86.43 kg reading across cold launch. Correct password plus typed `REPLACE` removed it. The post-replacement CSV matched the baseline byte for byte. | Host test kills the child after writes inside the replacement transaction and verifies original data plus a clean retry. The existing deterministic interruption fixture is host-only. Mid-transaction physical Android interruption and both iOS transfer directions remain open. |
| #10 and #11 / BACKUP-06, BACKUP-07, local deletion | Settings cancellation and wrong PIN preserved the protected journal. Correct PIN and typed `ERASE` returned first run. The external PDF, CSV and both archives retained their SHA-256 hashes. First-run restore required only the archive and its password. Cold launch skipped the old PIN, and new CSV bytes matched the baseline. | Host verifies credential exclusion, independent keys and password pairing. The earlier Android probe compared independent installation keys. The production build exposes no key-comparison diagnostic. Physical iOS transfer and fresh biometric enrollment remain open. |

Static analysis, 21 focused tests and the final serial full suite
passed. The full suite ran 102 enabled tests and skipped one opt-in
disk-exhaustion case. Earlier full runs encountered process-death test
timeouts. The final serial run passed the restore and both migration
interruption scenarios on host. Cross-platform criteria remain open,
including physical transfers in both iOS directions.

## 1.0.1 fixes and older Android — 11 December 2026

Source `9f10aff`, device-test release APK, fictional records. Methods and
hashes are in [implementation status](../IMPLEMENTATION_STATUS.md#101-device-gate-11-december-2026).

| Criterion | Evidence | Remaining |
|---|---|---|
| CORE-04, CORE-05 | Galaxy A14 5G: all seven reminder alarms survived an in-place app update and +1 h, +1 h and −2 h manual clock changes without the journal being opened. API 33 emulator: runtime notification prompt, seven alarms, `SECRET` test notification. | Physical OEM idle delivery. A contextual permission prompt from the regimen form (finding). |
| SECURITY-01 | A corrupted wrapped key showed the recoverable "Journal unavailable" screen. Nothing was deleted, and the same journal reopened once the entry was restored. Erase, then first-run restore, recovered the journal. | Copy for a permanently corrupted entry. |
| SECURITY-02 | PIN waits were neither skipped by +1 h nor extended by −2 h clock changes. Background and cold-start PIN gate and FLAG_SECURE passed on API 24, 28, 30 and 33 emulators. | Physical older-Android hardware. |
| BACKUP-04, EXPORT-01 | A backup saved over a larger existing file through DocumentsUI was truncated to the exact archive and restored. Backup, restore preview and PDF save passed on API 24, 28, 30 and 33 emulators, with a full replace on API 24. | Google Drive and other providers. |
| ACCESS-01 | New notices and errors are live regions with widget-test coverage. Samsung TalkBack ran on the Galaxy A14, but its spoken text can't be captured over adb. | A human TalkBack listen for the new notices and error messages. |
