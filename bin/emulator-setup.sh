#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/emulator-setup.sh — installs Android Emulator and creates the fitness_local_api36 AVD.' 'FITNESS_AVD selects another name; FITNESS_SYSTEM_IMAGE selects another SDK image.'
  exit 0
fi
[[ $# -eq 0 ]] || fitness_fail 'Usage: bin/emulator-setup.sh'
fitness_sdk
fitness_java
FITNESS_AVD="${FITNESS_AVD:-fitness_local_api36}"
[[ "$FITNESS_AVD" =~ ^[a-zA-Z0-9_.-]+$ ]] || fitness_fail 'Invalid AVD name.'
case "$(uname -m)" in
  x86_64) fitness_arch=x86_64 ;;
  aarch64|arm64) fitness_arch=arm64-v8a ;;
  *) fitness_fail 'Architecture not supported by this script.' ;;
esac
fitness_image="${FITNESS_SYSTEM_IMAGE:-system-images;android-36;google_apis;$fitness_arch}"
fitness_sdkmanager="$FITNESS_SDK/cmdline-tools/latest/bin/sdkmanager"
fitness_avdmanager="$FITNESS_SDK/cmdline-tools/latest/bin/avdmanager"
[[ -x "$fitness_sdkmanager" && -x "$fitness_avdmanager" ]] || fitness_fail 'Install Android SDK Command-line Tools (latest) from SDK Manager.'
printf 'Installing tools and image %s. Requires a network connection and disk space.\n' "$fitness_image"
"$fitness_sdkmanager" --sdk_root="$FITNESS_SDK" --install emulator "$fitness_image"
if "$FITNESS_SDK/emulator/emulator" -list-avds | awk -v name="$FITNESS_AVD" '$0 == name {found=1} END {exit !found}'; then
  printf 'AVD %s already exists; its data is kept.\n' "$FITNESS_AVD"
else
  # No force flag: never replace an existing AVD or wipe its data.
  "$fitness_avdmanager" create avd --name "$FITNESS_AVD" --package "$fitness_image" --device medium_phone <<< 'no'
fi
printf 'Done. Start it with bin/emulator.sh (AVD: %s).\n' "$FITNESS_AVD"
