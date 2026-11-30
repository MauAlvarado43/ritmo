#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/integration-test.sh [DEVICE_ID] [--gps] — Android/SQLite flows, reuse/deletion and real keyboard. --gps requires granted precise location and GPS movement; on an emulator use bin/gps-demo.sh.'
  exit 0
fi
[[ $# -le 2 ]] || fitness_fail 'Usage: bin/integration-test.sh [DEVICE_ID] [--gps]'
fitness_gps_args=()
if [[ $# -eq 2 ]]; then
  [[ "$2" == --gps ]] || fitness_fail 'The only supported second option is --gps.'
  fitness_gps_args+=(--dart-define=GPS_TEST=true)
fi
fitness_flutter
fitness_sdk
fitness_device "${1:-}"
fitness_lock
# Flutter defaults to uninstalling integration APKs. Preserve personal SQLite.
for fitness_suite in personal_flow workout_flow reuse_delete form_keyboard routine_navigation routine_order; do
  "$FITNESS_FLUTTER_BIN" test "integration_test/${fitness_suite}_test.dart" -d "$FITNESS_DEVICE" --no-uninstall "${fitness_gps_args[@]}"
done
