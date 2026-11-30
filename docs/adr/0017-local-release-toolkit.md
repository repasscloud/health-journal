# ADR 0017 — Local release toolkit (frk)

Builds, device deploys and releases use `frk`, a Dart command-line tool in the
separate `flutter-release-kit` repository. The same tool and the same
conventions serve every Flutter app. It replaces three repository scripts and
the repository-root `android.keystore` settings file:

- `scripts/release.sh`
- `scripts/verify-and-bump.sh`
- `scripts/deploy-android-review.sh`

Those scripts remain only as thin wrappers that point to `frk`.

`release.yaml` records the non-secret settings:
- targets;
- application ID;
- the production flavor for release builds;
- the review flavor and its `.ReviewEntry` guard for dev builds;
- the pinned upload-certificate SHA-256.

Signing values live outside the repository in
`~/.config/flutter-release/health-journal/android-signing.env` (mode 600,
folder 700). `frk` passes them to the signing Gradle process only, as
`FRK_RELEASE_SIGNING=1` and `FRK_ANDROID_*` environment variables.
`android/app/build.gradle.kts` applies distribution signing to the production
flavor only when `FRK_RELEASE_SIGNING=1` is set. In that case it fails on any
missing value, and it still rejects a combination with the device-test or
backup-probe packages. The review flavor always uses development signing.

A release (`frk release vX.Y.Z <targets>`) does the following:
1. Requires a clean release branch.
2. Fetches tags and accepts only a version strictly higher than the last
   `vX.Y.Z` tag. The first release may use the pubspec version.
3. Opens the upload key before building.
4. Runs analysis and tests.
5. Commits the new `version: X.Y.Z+N`.
6. Builds, and rejects a bundle that:
   - is debug-signed;
   - has a signer other than the pinned upload key;
   - has a manifest package other than `com.repasscloud.healthjournal`.
7. Writes artifacts, `SHA256SUMS` and a release record with the commit,
   artifact digests and signer digests.
8. Tags the commit.

Any failure undoes the commit, and no tag is created. frk never pushes and
never uploads; Play Console upload stays a manual, reviewed step. Quick builds
raise the build number without committing it, and never use distribution
signing.

The default web build stays the fictional demo (invariant 8). Release signing
for iOS is not yet handled by frk; it refuses an iOS release rather than
producing an unsigned one.
