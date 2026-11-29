#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/check-android.sh — pruebas Kotlin de recordatorios y sesiones del reloj.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Uso: bin/check-android.sh'
fitness_flutter
fitness_sdk
fitness_java
fitness_lock
"$FITNESS_ROOT/android/gradlew" -p "$FITNESS_ROOT/android" :app:testDebugUnitTest :wear:testDebugUnitTest
