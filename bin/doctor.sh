#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/doctor.sh — shows available tools and devices.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/doctor.sh'
fitness_flutter
fitness_sdk
fitness_lock
"$FITNESS_FLUTTER_BIN" doctor -v
"$FITNESS_ADB" devices -l
if [[ -x "$FITNESS_SDK/emulator/emulator" ]]; then
  "$FITNESS_SDK/emulator/emulator" -list-avds
fi
