#!/usr/bin/env bash
# Replaced by `frk build --deploy <device>` (flutter-release-kit), which builds the
# review flavor and refuses to replace an installed non-review build.
#   scripts/deploy-android-review.sh                     list devices
#   scripts/deploy-android-review.sh <device id|name>    build, install, launch
#   scripts/deploy-android-review.sh --emulator emulator-5554
set -euo pipefail
frk=$(command -v frk || echo "$HOME/.pub-cache/bin/frk")
[[ -x $frk ]] || { echo "frk is not installed: see ~/Developer/flutter-release-kit/docs/RELEASING.md part 2" >&2; exit 1; }
[[ ${1:-} == --emulator ]] && shift
[[ $# -eq 0 ]] && exec "$frk" run
exec "$frk" build --deploy "$1"
