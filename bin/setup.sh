#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/setup.sh — descarga dependencias y genera el código Drift.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Uso: bin/setup.sh'
fitness_flutter
fitness_lock
"$FITNESS_FLUTTER_BIN" pub get
dart run build_runner build
