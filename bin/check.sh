#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/check.sh — static analysis and local tests.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/check.sh'
fitness_flutter
fitness_lock
"$FITNESS_FLUTTER_BIN" analyze
"$FITNESS_FLUTTER_BIN" test
