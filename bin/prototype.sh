#!/usr/bin/env bash
set -euo pipefail

if [[ ${1:-} == --help ]]; then
  printf '%s\n' 'Uso: bin/prototype.sh [PUERTO]' 'Abre la vista previa HTML local de celular y reloj. Puerto por defecto: 4173.' 'Requiere Python 3. Ctrl+C cierra la vista previa.'
  exit 0
fi

if (( $# > 1 )); then
  printf '%s\n' 'Uso: bin/prototype.sh [PUERTO]' >&2
  exit 2
fi

prototype_port=${1:-4173}
if [[ ! $prototype_port =~ ^[0-9]{4,5}$ ]] || (( 10#$prototype_port < 1024 || 10#$prototype_port > 65535 )); then
  printf '%s\n' 'El puerto debe ser un número entre 1024 y 65535.' >&2
  exit 2
fi
if ! command -v python3 >/dev/null 2>&1; then
  printf '%s\n' 'Se requiere Python 3 para servir la vista previa.' >&2
  exit 1
fi

prototype_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
printf 'Prototipo: http://127.0.0.1:%s\nCtrl+C para cerrar.\n' "$prototype_port"
exec python3 -m http.server "$((10#$prototype_port))" --bind 127.0.0.1 --directory "$prototype_root/prototypes/training"
