#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/setup.sh — downloads dependencies and generates the Drift code.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/setup.sh'
fitness_flutter
fitness_lock
"$FITNESS_FLUTTER_BIN" pub get
dart run build_runner build
