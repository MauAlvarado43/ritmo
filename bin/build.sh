#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
fitness_mode="${1:-release}"
case "$fitness_mode" in
  --help) printf '%s\n' 'Uso: bin/build.sh [release|debug]' 'release (predeterminado): APK ARM64 para el Galaxy S24 Ultra.' 'debug: APK universal para emulador/teléfono.' 'Salida: dist/ritmo-phone-<modo>.apk'; exit 0 ;;
  debug|release) ;;
  *) fitness_fail 'Uso: bin/build.sh [release|debug]' ;;
esac
[[ $# -le 1 ]] || fitness_fail 'Uso: bin/build.sh [release|debug]'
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
