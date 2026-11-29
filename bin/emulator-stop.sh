#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/emulator-stop.sh [ID_EMULADOR] — cierra el emulador sin borrar sus datos.'
  exit 0
fi
[[ $# -le 1 ]] || fitness_fail 'Uso: bin/emulator-stop.sh [ID_EMULADOR]'
fitness_sdk
fitness_device "${1:-emulator-${FITNESS_EMULATOR_PORT:-5554}}"
[[ "$FITNESS_DEVICE" == emulator-* ]] || fitness_fail 'Este comando sólo cierra emuladores.'
"$FITNESS_ADB" -s "$FITNESS_DEVICE" emu kill
