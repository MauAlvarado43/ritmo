#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
fitness_mode="${1:-release}"
case "$fitness_mode" in
  --help) printf '%s\n' 'Usage: bin/build-watch.sh [release|debug]' 'release (default): Galaxy Watch companion APK.' 'debug: APK for debugging the companion.' 'Output: dist/ritmo-watch-<mode>.apk'; exit 0 ;;
  debug|release) ;;
  *) fitness_fail 'Usage: bin/build-watch.sh [release|debug]' ;;
esac
[[ $# -le 1 ]] || fitness_fail 'Usage: bin/build-watch.sh [release|debug]'
fitness_java
fitness_lock
cd -- "$FITNESS_ROOT/android"
if [[ "$fitness_mode" == release ]]; then
  ./gradlew :wear:assembleRelease
else
  ./gradlew :wear:assembleDebug
fi
fitness_export_apk \
  "$FITNESS_ROOT/build/wear/outputs/apk/$fitness_mode/wear-$fitness_mode.apk" \
  "ritmo-watch-$fitness_mode.apk"
