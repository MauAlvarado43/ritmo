#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/check.sh — verifica formato, análisis estático y pruebas locales.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Uso: bin/check.sh'
fitness_flutter
fitness_lock
dart format --output=none --set-exit-if-changed lib test integration_test
"$FITNESS_FLUTTER_BIN" analyze
"$FITNESS_FLUTTER_BIN" test
