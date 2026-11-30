#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/generate.sh — regenerates the Drift files.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/generate.sh'
fitness_flutter
fitness_lock
dart run build_runner build
