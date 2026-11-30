#!/usr/bin/env bash
# Replaced by `frk release` (flutter-release-kit). See docs/android-release.md.
#   scripts/release.sh v1.0.1 android   ==   frk release v1.0.1 android
set -euo pipefail
frk=$(command -v frk || echo "$HOME/.pub-cache/bin/frk")
[[ -x $frk ]] || { echo "frk is not installed: see ~/Developer/flutter-release-kit/docs/RELEASING.md part 2" >&2; exit 1; }
if [[ $# -eq 0 || $1 == --aab ]]; then
  echo "Releases now use frk and need a version, e.g.:  frk release v1.0.1 android" >&2
  exit 2
fi
exec "$frk" release "$@"
