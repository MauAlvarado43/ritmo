#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == --help ]]; then
  printf '%s\n' 'Usage: bin/prototype.sh [PORT]' 'Opens the local HTML preview of the phone and watch. Default port: 4173.' 'Requires Python 3. Ctrl+C closes the preview.'
  exit 0
fi

if (( $# > 1 )); then
  printf '%s\n' 'Usage: bin/prototype.sh [PORT]' >&2
  exit 2
fi

prototype_port=${1:-4173}
if [[ ! $prototype_port =~ ^[0-9]{4,5}$ ]] || (( 10#$prototype_port < 1024 || 10#$prototype_port > 65535 )); then
  printf '%s\n' 'The port must be a number between 1024 and 65535.' >&2
  exit 2
fi
if ! command -v python3 >/dev/null 2>&1; then
  printf '%s\n' 'Python 3 is required to serve the preview.' >&2
  exit 1
fi

prototype_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
printf 'Prototype: http://127.0.0.1:%s\nCtrl+C to close.\n' "$prototype_port"
exec python3 -m http.server "$((10#$prototype_port))" --bind 127.0.0.1 --directory "$prototype_root/prototypes/training"
