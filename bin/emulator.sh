#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Uso: bin/emulator.sh [--headless]' 'Abre el emulador y espera hasta que Android esté listo. Conserva datos entre reinicios.' 'FITNESS_AVD cambia el nombre; FITNESS_EMULATOR_PORT cambia el puerto (5554 por defecto).'
  exit 0
fi
[[ $# -le 1 && ( $# -eq 0 || "$1" == --headless ) ]] || fitness_fail 'Uso: bin/emulator.sh [--headless]'
fitness_sdk
FITNESS_AVD="${FITNESS_AVD:-fitness_local_api36}"
fitness_port="${FITNESS_EMULATOR_PORT:-5554}"
[[ "$fitness_port" =~ ^[0-9]{4}$ ]] || fitness_fail 'El puerto debe ser par, entre 5554 y 5682.'
[[ "$fitness_port" -ge 5554 && "$fitness_port" -le 5682 && $((fitness_port % 2)) -eq 0 ]] || fitness_fail 'El puerto debe ser par, entre 5554 y 5682.'
fitness_serial="emulator-$fitness_port"
fitness_emulator="$FITNESS_SDK/emulator/emulator"
[[ -x "$fitness_emulator" ]] || fitness_fail 'Falta Android Emulator. Ejecuta bin/emulator-setup.sh.'
[[ -x "$FITNESS_ADB" ]] || fitness_fail 'Falta adb en el Android SDK.'
"$FITNESS_ADB" start-server >/dev/null
if [[ "$("$FITNESS_ADB" -s "$fitness_serial" get-state 2>/dev/null || true)" == device ]]; then
  fitness_running_avd="$("$FITNESS_ADB" -s "$fitness_serial" emu avd name | tr -d '\r' | head -n 1)"
  [[ "$fitness_running_avd" == "$FITNESS_AVD" ]] || fitness_fail "El puerto $fitness_port ya corresponde a otro AVD ($fitness_running_avd)."
  printf 'El AVD %s ya está ejecutándose.\n' "$FITNESS_AVD"
else
  "$fitness_emulator" -list-avds | awk -v name="$FITNESS_AVD" '$0 == name {found=1} END {exit !found}' || fitness_fail 'AVD no encontrado. Ejecuta bin/emulator-setup.sh.'
  mkdir -p -- "$FITNESS_ROOT/.local"
  command -v setsid >/dev/null 2>&1 || fitness_fail 'Se necesita setsid (util-linux) para dejar el emulador abierto al terminar el script.'
  fitness_args=(-avd "$FITNESS_AVD" -port "$fitness_port" -no-snapshot-load -no-snapshot-save)
  if [[ "${1:-}" == --headless ]]; then
    fitness_args+=(-no-window -no-audio -gpu software)
  fi
  nohup setsid "$fitness_emulator" "${fitness_args[@]}" >"$FITNESS_ROOT/.local/emulator.log" 2>&1 </dev/null &
  fitness_pid=$!
  printf 'Iniciando %s (PID %s). Log: .local/emulator.log\n' "$FITNESS_AVD" "$fitness_pid"
fi
for ((fitness_attempt=0; fitness_attempt<180; fitness_attempt++)); do
  fitness_boot="$("$FITNESS_ADB" -s "$fitness_serial" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  if [[ "$fitness_boot" == 1 ]]; then
    printf 'Android listo: %s\nEjecutar app: bin/run.sh %s\nPrueba: bin/integration-test.sh %s\n' "$fitness_serial" "$fitness_serial" "$fitness_serial"
    exit 0
  fi
  if [[ -n "${fitness_pid:-}" ]] && ! kill -0 "$fitness_pid" 2>/dev/null; then
    tail -n 25 "$FITNESS_ROOT/.local/emulator.log" >&2
    fitness_fail 'El emulador terminó durante el arranque.'
  fi
  sleep 1
done
fitness_fail 'Android no terminó de arrancar en 180 s. Revisa .local/emulator.log; no se han borrado sus datos.'
