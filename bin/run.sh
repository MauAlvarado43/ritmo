#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/run.sh [ID_DISPOSITIVO] [opciones de flutter run]' 'Sin ID, selecciona el único dispositivo Android conectado.'
  exit 0
fi
fitness_flutter
fitness_sdk
fitness_device "${1:-}"
if [[ $# -gt 0 ]]; then shift; fi
fitness_lock
"$FITNESS_FLUTTER_BIN" run -d "$FITNESS_DEVICE" "$@"
