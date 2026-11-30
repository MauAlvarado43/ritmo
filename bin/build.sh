#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
fitness_mode="${1:-release}"
case "$fitness_mode" in
  --help) printf '%s\n' 'Usage: bin/build.sh [release|debug]' 'release (default): ARM64 APK for the Galaxy S24 Ultra.' 'debug: universal APK for emulator/phone.' 'Output: dist/ritmo-phone-<mode>.apk'; exit 0 ;;
  debug|release) ;;
  *) fitness_fail 'Usage: bin/build.sh [release|debug]' ;;
esac
[[ $# -le 1 ]] || fitness_fail 'Usage: bin/build.sh [release|debug]'
fitness_flutter
fitness_lock
if [[ "$fitness_mode" == debug ]]; then
  "$FITNESS_FLUTTER_BIN" build apk --debug
else
  "$FITNESS_FLUTTER_BIN" build apk --release --target-platform android-arm64
fi
fitness_export_apk \
  "$FITNESS_ROOT/build/app/outputs/flutter-apk/app-$fitness_mode.apk" \
  "ritmo-phone-$fitness_mode.apk"
