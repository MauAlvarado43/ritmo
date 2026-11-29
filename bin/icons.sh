#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/icons.sh — rasteriza assets/branding/ritmo.svg para los iconos Android. Requiere Python + cairosvg.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Uso: bin/icons.sh'
python - <<'PY'
from pathlib import Path
import cairosvg
source = Path('assets/branding/ritmo.svg').read_bytes()
for density, size in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
    target = Path('android/app/src/main/res') / f'mipmap-{density}' / 'ic_launcher.png'
    target.parent.mkdir(parents=True, exist_ok=True)
    cairosvg.svg2png(bytestring=source, write_to=str(target), output_width=size, output_height=size)
print('Iconos generados desde el SVG propio de Ritmo.')
PY
