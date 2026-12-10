# Android build and release verification

Builds, device deploys and releases use `frk` from
[flutter-release-kit](../../flutter-release-kit/doc/RELEASING.md)
(`~/Developer/flutter-release-kit`). It works the same way in every app. The
full step-by-step guide, including the Google Play Console steps, is
`~/Developer/flutter-release-kit/doc/RELEASING.md`. This page only covers
Health Journal specifics. Settings are in [`release.yaml`](../release.yaml);
see [ADR 0017](adr/0017-local-release-toolkit.md).

## Everyday commands

```sh
frk doctor                         # tools, release.yaml, key, permissions
frk run                            # list devices; frk run "<device>" for hot reload
frk build --deploy <device>        # review build on a phone/emulator/simulator
frk build android                  # quick review APK (debug key); +1 build number
frk release v1.0.1 android --dry-run
frk release v1.0.1 android         # signed production .aab into dist/v1.0.1/
git push origin main v1.0.1        # frk never pushes
```

## Flavors and signing

- **Quick builds, deploys and `frk run` use the `review` flavor**
  (`lib/main_review.dart`, debug key).
  - On Android, frk refuses to replace an installed app unless it has the
    review-only `.ReviewEntry` activity, because a production install may hold
    real records.
  - `--prod` builds the production flavor instead, still debug-signed.
- **`frk release` builds only the `production` flavor**, as an `.aab` for
  Google Play.
  - It passes `FRK_RELEASE_SIGNING=1` and the `FRK_ANDROID_*` values to
    Gradle. `android/app/build.gradle.kts` applies them to the production
    flavor only.
  - The build fails if a value is missing, and it can never combine with the
    device-test or backup-probe packages.
  - Every other build uses development signing.
- **Signing settings** live outside the repository in
  `~/.config/flutter-release/health-journal/android-signing.env` (mode 600,
  folder 700). It holds:
  - `ANDROID_KEYSTORE`
  - `ANDROID_STORE_PASSWORD`
  - `ANDROID_KEY_ALIAS`
  - `ANDROID_KEY_PASSWORD`
- **The upload key** is `~/.android-keys/health-journal/upload.p12`.
  - Its certificate SHA-256 is pinned in `release.yaml`
    (`upload_cert_sha256`), so frk refuses any other key.
  - Google Play keeps the app signing key (Play App Signing).
- **The old repository-root `android.keystore` settings file is retired.**
  `frk doctor` warns while it still exists.

## What a release checks and records

`frk release vX.Y.Z android`:
1. Requires a clean `main`.
2. Fetches tags and rejects any version that isn't higher than the last
   `vX.Y.Z` tag.
3. Opens the upload key before building.
4. Runs `flutter analyze` and `flutter test`.
5. Commits `version: X.Y.Z+N`.
6. Builds `flutter build appbundle --release --flavor production`.
7. Rejects a bundle that:
   - is debug-signed;
   - is signed by any key other than the upload key;
   - doesn't declare `com.repasscloud.healthjournal`.
8. Writes `dist/vX.Y.Z/`:
   - `health-journal-X.Y.Z+N.aab`;
   - `SHA256SUMS`;
   - `release-record.txt`, with the commit, artifact SHA-256 and signer
     digest, for the acceptance matrix.
9. Tags `vX.Y.Z`. On any failure it undoes the commit and creates no tag.

For a manual cross-check of a production APK:
- verify the signer with `apksigner verify --print-certs`;
- check the package ID with `apkanalyzer manifest application-id`.

Before uploading, run the Google Play gates on the signed bundle:

```sh
python3 tool/android_release_check.py dist/vX.Y.Z/health-journal-X.Y.Z+N.aab
```

It fails if any 64-bit native library is not 16 KB page-aligned, or if the
bundled RxTerms catalogue differs from `assets/rxterms/release.json`. On an
APK it also checks `targetSdkVersion >= 36` and 16 KB zip alignment. Gradle
refuses to build at all below target API 36. Checked on 10 December 2026 with
a locally built, debug-signed production APK and AAB: all native libraries are
16 KB or 64 KB aligned, and the target and compile SDK are 36.

See the Flutter
[Android signing and release instructions](https://docs.flutter.dev/deployment/android).

The signing hookup was verified with a disposable local certificate on
19 November 2026. On 30 November 2026 the frk flow produced a production
`.aab` signed with the upload key (SHA-256 `B4:7A:…:98:8E`), in a scratch copy
of the repository. Still outstanding before release:
- publisher identity;
- the store listing;
- publication approval.

## Fictional Android backup benchmark

```sh
ORG_GRADLE_PROJECT_healthJournalDeviceTest=true \
ORG_GRADLE_PROJECT_healthJournalBackupProbe=true \
flutter build apk --release --flavor production -t tool/android_backup_probe.dart
```

Verify the application ID is `com.repasscloud.healthjournal.backupprobe`
before installing. Launch the probe and look for
`HEALTH_JOURNAL_BACKUP_PROOF:PASS` in Flutter's device log. No real journal
records are needed. The probe times the Argon2id implementation separately
from export and restore. See [implementation status](../IMPLEMENTATION_STATUS.md)
for the device, artifact, parameters and elapsed times.
