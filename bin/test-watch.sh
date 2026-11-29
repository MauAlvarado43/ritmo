#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/test-watch.sh ID_EMULADOR_WEAR' 'Comprueba Room y su migración. Prepara una rutina de ejemplo solo en un emulador Wear.'
  exit 0
fi
[[ $# -eq 1 && "$1" == emulator-* ]] || fitness_fail 'Indica un emulador Wear explícito; no se ejecuta contra dispositivos personales.'
fitness_sdk
fitness_java
fitness_device "$1"
[[ "$("$FITNESS_ADB" -s "$FITNESS_DEVICE" shell getprop ro.build.characteristics)" == *watch* ]] || fitness_fail 'El dispositivo debe ser un emulador Wear OS.'
fitness_lock
"$FITNESS_ROOT/android/gradlew" -p "$FITNESS_ROOT/android" :wear:assembleDebug :wear:assembleDebugAndroidTest
"$FITNESS_ADB" -s "$FITNESS_DEVICE" install -r "$FITNESS_ROOT/build/wear/outputs/apk/debug/wear-debug.apk"
"$FITNESS_ADB" -s "$FITNESS_DEVICE" install -r "$FITNESS_ROOT/build/wear/outputs/apk/androidTest/debug/wear-debug-androidTest.apk"
"$FITNESS_ADB" -s "$FITNESS_DEVICE" shell am instrument -w dev.localfirst.fitness_local_first.test/androidx.test.runner.AndroidJUnitRunner
