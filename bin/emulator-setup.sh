#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/emulator-setup.sh — instala Android Emulator y crea el AVD fitness_local_api36.' 'FITNESS_AVD permite elegir otro nombre; FITNESS_SYSTEM_IMAGE permite otra imagen SDK.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Uso: bin/emulator-setup.sh'
fitness_sdk
fitness_java
FITNESS_AVD="${FITNESS_AVD:-fitness_local_api36}"
[[ "$FITNESS_AVD" =~ ^[a-zA-Z0-9_.-]+$ ]] || fitness_fail 'Nombre AVD inválido.'
case "$(uname -m)" in
  x86_64) fitness_arch=x86_64 ;;
  aarch64|arm64) fitness_arch=arm64-v8a ;;
  *) fitness_fail 'Arquitectura no soportada por este script.' ;;
esac
fitness_image="${FITNESS_SYSTEM_IMAGE:-system-images;android-36;google_apis;$fitness_arch}"
fitness_sdkmanager="$FITNESS_SDK/cmdline-tools/latest/bin/sdkmanager"
fitness_avdmanager="$FITNESS_SDK/cmdline-tools/latest/bin/avdmanager"
[[ -x "$fitness_sdkmanager" && -x "$fitness_avdmanager" ]] || fitness_fail 'Instala Android SDK Command-line Tools (latest) desde SDK Manager.'
printf 'Instalando herramientas e imagen %s. Requiere conexión y espacio en disco.\n' "$fitness_image"
"$fitness_sdkmanager" --sdk_root="$FITNESS_SDK" --install emulator "$fitness_image"
if "$FITNESS_SDK/emulator/emulator" -list-avds | awk -v name="$FITNESS_AVD" '$0 == name {found=1} END {exit !found}'; then
  printf 'El AVD %s ya existe; se conservan sus datos.\n' "$FITNESS_AVD"
else
  # No force flag: never replace an existing AVD or wipe its data.
  "$fitness_avdmanager" create avd --name "$FITNESS_AVD" --package "$fitness_image" --device medium_phone <<< 'no'
fi
printf 'Listo. Inicia con bin/emulator.sh (AVD: %s).\n' "$FITNESS_AVD"
