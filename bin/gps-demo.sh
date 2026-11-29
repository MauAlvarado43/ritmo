#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/gps-demo.sh [ID_EMULADOR] — envía una ruta GPS simulada durante 90 s. Sólo para emuladores.' 'Abre Carrera y pulsa Play. Los datos son simulados, no una carrera real.'
  exit 0
fi
[[ $# -le 1 ]] || fitness_fail 'Uso: bin/gps-demo.sh [ID_EMULADOR]'
fitness_sdk
fitness_device "${1:-emulator-5554}"
[[ "$FITNESS_DEVICE" == emulator-* ]] || fitness_fail 'GPS demo sólo admite emuladores, nunca teléfonos físicos.'
printf '%s\n' 'Ruta simulada para probar GPS. Duración aproximada: 90 s.'
for ((fitness_point=0; fitness_point<45; fitness_point++)); do
  fitness_lat="$(awk -v i="$fitness_point" 'BEGIN {printf "%.6f", 19.4326 + i * 0.0001}')"
  "$FITNESS_ADB" -s "$FITNESS_DEVICE" emu geo fix -99.1332 "$fitness_lat" >/dev/null
  sleep 2
done
