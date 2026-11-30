#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/check-android.sh — Kotlin tests for reminders and watch sessions.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/check-android.sh'
fitness_flutter
fitness_sdk
fitness_java
fitness_lock
"$FITNESS_ROOT/android/gradlew" -p "$FITNESS_ROOT/android" :app:testDebugUnitTest :wear:testDebugUnitTest
