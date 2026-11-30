#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/gps-demo.sh [EMULATOR_ID] — sends a simulated GPS route for 90 s. Emulators only.' 'Open Carrera and press Play. The data is simulated, not a real run.'
  exit 0
fi
[[ $# -le 1 ]] || fitness_fail 'Usage: bin/gps-demo.sh [EMULATOR_ID]'
fitness_sdk
fitness_device "${1:-emulator-5554}"
[[ "$FITNESS_DEVICE" == emulator-* ]] || fitness_fail 'The GPS demo only supports emulators, never physical phones.'
printf '%s\n' 'Simulated route for GPS testing. Approximate duration: 90 s.'
for ((fitness_point=0; fitness_point<45; fitness_point++)); do
  fitness_lat="$(awk -v i="$fitness_point" 'BEGIN {printf "%.6f", 19.4326 + i * 0.0001}')"
  "$FITNESS_ADB" -s "$FITNESS_DEVICE" emu geo fix -99.1332 "$fitness_lat" >/dev/null
  sleep 2
done
