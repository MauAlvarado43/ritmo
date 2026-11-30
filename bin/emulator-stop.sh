#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/emulator-stop.sh [EMULATOR_ID] — closes the emulator without erasing its data.'
  exit 0
fi
[[ $# -le 1 ]] || fitness_fail 'Usage: bin/emulator-stop.sh [EMULATOR_ID]'
fitness_sdk
fitness_device "${1:-emulator-${FITNESS_EMULATOR_PORT:-5554}}"
[[ "$FITNESS_DEVICE" == emulator-* ]] || fitness_fail 'This command only closes emulators.'
"$FITNESS_ADB" -s "$FITNESS_DEVICE" emu kill
