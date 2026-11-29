#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/integration-test.sh [ID_DISPOSITIVO] [--gps] — flujos Android/SQLite, reutilización/borrado y teclado real. --gps requiere ubicación precisa concedida y movimiento GPS; en emulador usa bin/gps-demo.sh.'
  exit 0
fi
[[ $# -le 2 ]] || fitness_fail 'Uso: bin/integration-test.sh [ID_DISPOSITIVO] [--gps]'
fitness_gps_args=()
if [[ $# -eq 2 ]]; then
  [[ "$2" == --gps ]] || fitness_fail 'La segunda opción disponible es --gps.'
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
