#!/usr/bin/env bash
# Shared helpers; source this file from the executable scripts.
set -euo pipefail

FITNESS_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd -- "$FITNESS_ROOT"

fitness_fail() {
  printf 'Error: %s\n' "$*" >&2
  exit 1
}

fitness_export_apk() {
  local fitness_source="$1"
  local fitness_destination="$FITNESS_ROOT/dist/$2"
  [[ -s "$fitness_source" ]] || fitness_fail "No se encontró el APK compilado: $fitness_source"
  mkdir -p -- "$FITNESS_ROOT/dist"
  cp -- "$fitness_source" "$fitness_destination"
  printf 'APK: %s\n' "$fitness_destination"
}

fitness_property() {
  local fitness_key="$1"
  if [[ -f "$FITNESS_ROOT/android/local.properties" ]]; then
    sed -n "s/^${fitness_key}=//p" "$FITNESS_ROOT/android/local.properties" | tr -d '\r' | head -n 1
  fi
}

fitness_flutter() {
  local fitness_candidate
  if [[ -n "${FITNESS_FLUTTER:-}" ]]; then
    [[ -x "$FITNESS_FLUTTER" ]] || fitness_fail "FITNESS_FLUTTER debe apuntar al ejecutable de Flutter."
    FITNESS_FLUTTER_BIN="$FITNESS_FLUTTER"
  elif command -v flutter >/dev/null 2>&1; then
    FITNESS_FLUTTER_BIN="$(command -v flutter)"
  else
    fitness_candidate="$(fitness_property 'flutter\.sdk')"
    if [[ -n "$fitness_candidate" && -x "$fitness_candidate/bin/flutter" ]]; then
      FITNESS_FLUTTER_BIN="$fitness_candidate/bin/flutter"
    elif [[ -x /opt/flutter/bin/flutter ]]; then
      FITNESS_FLUTTER_BIN=/opt/flutter/bin/flutter
    else
      fitness_fail "Flutter no encontrado. Añádelo a PATH o configura FITNESS_FLUTTER=/ruta/flutter/bin/flutter."
    fi
  fi
  export PATH="$(dirname -- "$FITNESS_FLUTTER_BIN"):$PATH"
}

fitness_sdk() {
  FITNESS_SDK="${FITNESS_ANDROID_SDK:-${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}}"
  if [[ -z "$FITNESS_SDK" ]]; then
    FITNESS_SDK="$(fitness_property 'sdk\.dir')"
  fi
  if [[ -z "$FITNESS_SDK" && -d "$HOME/Android/Sdk" ]]; then
    FITNESS_SDK="$HOME/Android/Sdk"
  fi
  [[ -d "$FITNESS_SDK" ]] || fitness_fail "Android SDK no encontrado. Configura FITNESS_ANDROID_SDK=/ruta/al/Sdk."
  export ANDROID_HOME="$FITNESS_SDK"
  export PATH="$FITNESS_SDK/platform-tools:$FITNESS_SDK/emulator:$PATH"
  FITNESS_ADB="$FITNESS_SDK/platform-tools/adb"
  # avdmanager and emulator can choose different defaults on XDG desktops.
  if [[ -n "${FITNESS_AVD_DIRECTORY:-}" ]]; then
    export ANDROID_AVD_HOME="$FITNESS_AVD_DIRECTORY"
  elif [[ -z "${ANDROID_AVD_HOME:-}" ]]; then
    if [[ -d "${XDG_CONFIG_HOME:-$HOME/.config}/.android/avd" ]]; then
      export ANDROID_AVD_HOME="${XDG_CONFIG_HOME:-$HOME/.config}/.android/avd"
    else
      export ANDROID_AVD_HOME="$HOME/.android/avd"
    fi
  fi
}

fitness_java() {
  if [[ -n "${FITNESS_JAVA_HOME:-}" ]]; then
    [[ -x "$FITNESS_JAVA_HOME/bin/java" ]] || fitness_fail "FITNESS_JAVA_HOME no contiene bin/java."
    export JAVA_HOME="$FITNESS_JAVA_HOME"
  elif [[ -d /usr/lib/jvm/java-17-openjdk ]]; then
    export JAVA_HOME=/usr/lib/jvm/java-17-openjdk
  fi
  if [[ -n "${JAVA_HOME:-}" ]]; then
    export PATH="$JAVA_HOME/bin:$PATH"
  fi
}

# Flutter writes shared Android plugin metadata. Serialize commands per project.
fitness_lock() {
  command -v flock >/dev/null 2>&1 || fitness_fail "Se necesita flock (util-linux) para evitar compilaciones Flutter concurrentes."
  mkdir -p -- "$FITNESS_ROOT/.local"
  exec 9>"$FITNESS_ROOT/.local/flutter.lock"
  # ADB/logcat can outlive Flutter and retain FD 9. Explicitly unlock the
  # shared open-file description when the command exits.
  trap 'flock -u 9 2>/dev/null || true' EXIT
  if ! flock -n 9; then
    printf '%s\n' 'Esperando a que termine otro comando Flutter del proyecto…'
    flock 9
  fi
}

fitness_device() {
  FITNESS_DEVICE="${1:-}"
  [[ -x "$FITNESS_ADB" ]] || fitness_fail "Falta adb en el Android SDK."
  if [[ -z "$FITNESS_DEVICE" ]]; then
    local fitness_devices
    fitness_devices="$("$FITNESS_ADB" devices | awk 'NR > 1 && $2 == "device" {print $1}')"
    [[ -n "$fitness_devices" ]] || fitness_fail "No hay dispositivos listos. Inicia bin/emulator.sh o conecta el teléfono."
    if [[ "$(printf '%s\n' "$fitness_devices" | wc -l)" -ne 1 ]]; then
      printf '%s\n' "$fitness_devices" >&2
      fitness_fail "Hay varios dispositivos; indica su ID como primer argumento."
    fi
    FITNESS_DEVICE="$fitness_devices"
  fi
  [[ "$("$FITNESS_ADB" -s "$FITNESS_DEVICE" get-state 2>/dev/null || true)" == device ]] || fitness_fail "El dispositivo $FITNESS_DEVICE no está conectado/autorizado."
}
