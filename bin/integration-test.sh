#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/integration-test.sh [DEVICE_ID] — goes through the app on an emulator, with a database of its own.'
  exit 0
fi
[[ $# -le 1 ]] || fitness_fail 'Usage: bin/integration-test.sh [DEVICE_ID]'
fitness_flutter
fitness_sdk
fitness_device "${1:-}"
[[ "$FITNESS_DEVICE" == emulator-* ]] || fitness_fail 'Only on an emulator: it writes example data.'
fitness_lock
"$FITNESS_FLUTTER_BIN" test integration_test/app_test.dart -d "$FITNESS_DEVICE" --no-uninstall
