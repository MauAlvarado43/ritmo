#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
fitness_mode="${1:-release}"
case "$fitness_mode" in
  --help) printf '%s\n' 'Uso: bin/build-watch.sh [release|debug]' 'release (predeterminado): APK companion del Galaxy Watch.' 'debug: APK para depurar el companion.' 'Salida: dist/ritmo-watch-<modo>.apk'; exit 0 ;;
  debug|release) ;;
  *) fitness_fail 'Uso: bin/build-watch.sh [release|debug]' ;;
esac
[[ $# -le 1 ]] || fitness_fail 'Uso: bin/build-watch.sh [release|debug]'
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
