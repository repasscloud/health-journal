#!/usr/bin/env bash
# Build a distribution-signed Android App Bundle (.aab) for Google Play.
#
#   scripts/release.sh          build + verify the production .aab into dist/
#   scripts/release.sh --aab    same (explicit form)
#
# Signing settings are read from android.keystore at the repository root
# (git-ignored, never commit it). It is a plain KEY=value file, not a keystore:
#
#   HEALTH_JOURNAL_KEYSTORE=/Users/you/.android-keys/health-journal-upload.jks
#   HEALTH_JOURNAL_STORE_PASSWORD=...
#   HEALTH_JOURNAL_KEY_ALIAS=upload
#   HEALTH_JOURNAL_KEY_PASSWORD=...
#
# Pass --config <file> to read a different file. The values are exported to the
# build, which runs:
#
#   ORG_GRADLE_PROJECT_healthJournalDistribution=true \
#     flutter build appbundle --release --flavor production
#
# The bundle is then checked: it must not be debug-signed, and its signer must
# match the certificate for HEALTH_JOURNAL_KEY_ALIAS in HEALTH_JOURNAL_KEYSTORE.
# See docs/android-release.md.
set -Eeuo pipefail

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"

die() { echo "ERROR: $*" >&2; exit 1; }
step() { printf '\n==> %s\n' "$*"; }

config=android.keystore
while [[ $# -gt 0 ]]; do
  case $1 in
    --aab) ;;
    --config)
      [[ $# -ge 2 ]] || die '--config needs a file path'
      config=$2
      shift
      ;;
    -h|--help) sed -n '2,23p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "ERROR: unknown option $1 (try --help)" >&2; exit 2 ;;
  esac
  shift
done

[[ -f pubspec.yaml ]] || die 'pubspec.yaml not found at repository root.'
for tool in flutter keytool shasum; do
  command -v "$tool" >/dev/null 2>&1 || die "$tool is not installed."
done

# --- Read signing settings -------------------------------------------------
[[ -f $config ]] || die "$config not found. Create it with the four HEALTH_JOURNAL_* settings (see --help)."

config_dir=$(cd "$(dirname "$config")" && pwd -P)
case $config_dir/ in
  "$(pwd -P)"/*)
    if git ls-files --error-unmatch "$config" >/dev/null 2>&1; then
      die "$config is tracked by git. Remove it from the repository (git rm --cached $config) and rotate the passwords."
    fi
    git check-ignore -q "$config" || echo "WARNING: $config is not git-ignored; add it to .gitignore." >&2
    ;;
esac

perms=$(stat -f '%Lp' "$config" 2>/dev/null || stat -c '%a' "$config")
if [[ ${perms: -2} != 00 ]]; then
  echo "WARNING: $config is readable by other users (mode $perms); run: chmod 600 $config" >&2
fi

# Parse KEY=value lines without executing the file. Values are taken verbatim
# after the first '=', so passwords may contain spaces, '=' or '#'.
HEALTH_JOURNAL_KEYSTORE=''
HEALTH_JOURNAL_STORE_PASSWORD=''
HEALTH_JOURNAL_KEY_ALIAS=''
HEALTH_JOURNAL_KEY_PASSWORD=''
line_no=0
while IFS= read -r line || [[ -n $line ]]; do
  line_no=$((line_no + 1))
  line=${line%$'\r'}
  [[ $line =~ ^[[:space:]]*(#|$) ]] && continue
  [[ $line == *=* ]] || die "$config line $line_no is not KEY=value."
  key=${line%%=*}
  key=${key//[[:space:]]/}
  key=${key#export}
  value=${line#*=}
  case $key in
    HEALTH_JOURNAL_KEYSTORE) HEALTH_JOURNAL_KEYSTORE=$value ;;
    HEALTH_JOURNAL_STORE_PASSWORD) HEALTH_JOURNAL_STORE_PASSWORD=$value ;;
    HEALTH_JOURNAL_KEY_ALIAS) HEALTH_JOURNAL_KEY_ALIAS=$value ;;
    HEALTH_JOURNAL_KEY_PASSWORD) HEALTH_JOURNAL_KEY_PASSWORD=$value ;;
    *) die "$config line $line_no has unknown setting '$key'." ;;
  esac
done < "$config"

for name in HEALTH_JOURNAL_KEYSTORE HEALTH_JOURNAL_STORE_PASSWORD HEALTH_JOURNAL_KEY_ALIAS HEALTH_JOURNAL_KEY_PASSWORD; do
  [[ -n ${!name} ]] || die "$config is missing $name."
done

# Gradle's file() does not expand '~', so do it here.
[[ $HEALTH_JOURNAL_KEYSTORE == '~/'* ]] && HEALTH_JOURNAL_KEYSTORE="$HOME/${HEALTH_JOURNAL_KEYSTORE#'~/'}"
[[ $HEALTH_JOURNAL_KEYSTORE == /* ]] || HEALTH_JOURNAL_KEYSTORE="$repo_root/$HEALTH_JOURNAL_KEYSTORE"
[[ -f $HEALTH_JOURNAL_KEYSTORE ]] || die "keystore not found: $HEALTH_JOURNAL_KEYSTORE"
case $HEALTH_JOURNAL_KEYSTORE in
  "$repo_root"/*) die 'the keystore is inside the repository; keep it outside (see docs/android-release.md).' ;;
esac

export HEALTH_JOURNAL_KEYSTORE HEALTH_JOURNAL_STORE_PASSWORD HEALTH_JOURNAL_KEY_ALIAS HEALTH_JOURNAL_KEY_PASSWORD

# --- Version and source commit ---------------------------------------------
version_line=$(grep -m1 '^version:' pubspec.yaml) || die 'no version: line in pubspec.yaml'
full_version=${version_line#version:}
full_version=${full_version//[[:space:]]/}
version=${full_version%%+*}
build_number=${full_version#*+}
[[ $build_number != "$full_version" ]] || die "pubspec.yaml version needs a build number, e.g. $version+1"

commit=$(git rev-parse HEAD)
dirty=''
if [[ -n $(git status --porcelain --untracked-files=no) ]]; then
  dirty=' (with uncommitted changes)'
  echo "WARNING: the working tree has uncommitted changes; the bundle won't match commit ${commit:0:12}." >&2
fi
echo "Building Health Journal $version (build $build_number) from ${commit:0:12}$dirty"

# --- Authorized certificate (read before the slow build) -------------------
step 'Reading the upload key certificate'
key_certs=$(keytool -list -v -keystore "$HEALTH_JOURNAL_KEYSTORE" \
  -alias "$HEALTH_JOURNAL_KEY_ALIAS" -storepass:env HEALTH_JOURNAL_STORE_PASSWORD 2>&1) ||
  die "keytool could not open alias '$HEALTH_JOURNAL_KEY_ALIAS' in the keystore (wrong password or alias?)"
key_sha256=$(sed -n 's/^[[:space:]]*SHA256: //p' <<<"$key_certs" | head -1)
[[ -n $key_sha256 ]] || die 'could not read the upload key SHA-256 fingerprint'
echo "Upload key: $(sed -n 's/^Owner: //p' <<<"$key_certs" | head -1)"

# --- Build -----------------------------------------------------------------
step 'Building distribution-signed app bundle (production flavor)'
# Distribution signing must never combine with the isolated device-test package.
unset ORG_GRADLE_PROJECT_healthJournalDeviceTest ORG_GRADLE_PROJECT_healthJournalBackupProbe
ORG_GRADLE_PROJECT_healthJournalDistribution=true \
  flutter build appbundle --release --flavor production
bundle=build/app/outputs/bundle/productionRelease/app-production-release.aab
[[ -f $bundle ]] || die "build finished but $bundle is missing"

# --- Verify ----------------------------------------------------------------
step 'Verifying bundle signature'
bundle_certs=$(keytool -printcert -jarfile "$bundle") || die 'keytool could not read the bundle signature'
bundle_signer=$(sed -n 's/^Owner: //p' <<<"$bundle_certs" | head -1)
bundle_sha256=$(sed -n 's/^[[:space:]]*SHA256: //p' <<<"$bundle_certs" | head -1)
echo "Signer: $bundle_signer"
[[ -n $bundle_signer && -n $bundle_sha256 ]] || die 'could not read the bundle signer'
[[ $bundle_signer == *'CN=Android Debug'* ]] && die 'bundle is signed with the DEBUG key; do not upload it'
[[ $bundle_sha256 == "$key_sha256" ]] ||
  die "bundle signer ($bundle_sha256) does not match the upload key ($key_sha256)"
echo "Signer SHA-256: $bundle_sha256 (matches the upload key)"

# --- Package ---------------------------------------------------------------
step 'Packaging into dist/'
mkdir -p dist
name="health-journal-$version+$build_number"
cp "$bundle" "dist/$name.aab"
(cd dist && shasum -a 256 "$name.aab" > "$name.aab.sha256")
artifact_sha256=$(cut -d' ' -f1 "dist/$name.aab.sha256")
cat > "dist/$name.aab.txt" <<EOF
artifact:        $name.aab
artifact sha256: $artifact_sha256
version:         $full_version
source commit:   $commit$dirty
signer:          $bundle_signer
signer sha256:   $bundle_sha256
built:           $(date -u +%Y-%m-%dT%H:%M:%SZ)
EOF

echo "dist/$name.aab"
echo "dist/$name.aab.sha256  $artifact_sha256"
echo "dist/$name.aab.txt     (source commit and digests for the acceptance matrix)"
echo
echo "Upload dist/$name.aab in Google Play Console. Play rejects a build number it has"
echo "already received ($build_number), so bump pubspec.yaml before the next upload."
