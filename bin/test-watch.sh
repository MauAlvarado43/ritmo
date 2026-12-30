#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/test-watch.sh — the rules of the watch session and its messages to the phone.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/test-watch.sh'
fitness_java
fitness_lock
"$FITNESS_ROOT/android/gradlew" -p "$FITNESS_ROOT/android" :wear:testDebugUnitTest
