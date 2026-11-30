#!/usr/bin/env bash
set -euo pipefail
source "$(dirname -- "${BASH_SOURCE[0]}")/_common.sh"
if [[ "${1:-}" == --help ]]; then
  printf '%s\n' 'Usage: bin/emulator.sh [--headless]' 'Opens the emulator and waits until Android is ready. Keeps data across restarts.' 'FITNESS_AVD changes the name; FITNESS_EMULATOR_PORT changes the port (5554 by default).'
  exit 0
fi
[[ $# -le 1 && ( $# -eq 0 || "$1" == --headless ) ]] || fitness_fail 'Usage: bin/emulator.sh [--headless]'
fitness_sdk
FITNESS_AVD="${FITNESS_AVD:-fitness_local_api36}"
fitness_port="${FITNESS_EMULATOR_PORT:-5554}"
[[ "$fitness_port" =~ ^[0-9]{4}$ ]] || fitness_fail 'The port must be even, between 5554 and 5682.'
[[ "$fitness_port" -ge 5554 && "$fitness_port" -le 5682 && $((fitness_port % 2)) -eq 0 ]] || fitness_fail 'The port must be even, between 5554 and 5682.'
fitness_serial="emulator-$fitness_port"
fitness_emulator="$FITNESS_SDK/emulator/emulator"
[[ -x "$fitness_emulator" ]] || fitness_fail 'Android Emulator is missing. Run bin/emulator-setup.sh.'
[[ -x "$FITNESS_ADB" ]] || fitness_fail 'adb is missing from the Android SDK.'
"$FITNESS_ADB" start-server >/dev/null
if [[ "$("$FITNESS_ADB" -s "$fitness_serial" get-state 2>/dev/null || true)" == device ]]; then
  fitness_running_avd="$("$FITNESS_ADB" -s "$fitness_serial" emu avd name | tr -d '\r' | head -n 1)"
  [[ "$fitness_running_avd" == "$FITNESS_AVD" ]] || fitness_fail "Port $fitness_port already belongs to another AVD ($fitness_running_avd)."
  printf 'AVD %s is already running.\n' "$FITNESS_AVD"
else
  "$fitness_emulator" -list-avds | awk -v name="$FITNESS_AVD" '$0 == name {found=1} END {exit !found}' || fitness_fail 'AVD not found. Run bin/emulator-setup.sh.'
  mkdir -p -- "$FITNESS_ROOT/.local"
  command -v setsid >/dev/null 2>&1 || fitness_fail 'setsid (util-linux) is required to keep the emulator open after the script ends.'
  fitness_args=(-avd "$FITNESS_AVD" -port "$fitness_port" -no-snapshot-load -no-snapshot-save)
  if [[ "${1:-}" == --headless ]]; then
    fitness_args+=(-no-window -no-audio -gpu software)
  fi
  nohup setsid "$fitness_emulator" "${fitness_args[@]}" >"$FITNESS_ROOT/.local/emulator.log" 2>&1 </dev/null &
  fitness_pid=$!
  printf 'Starting %s (PID %s). Log: .local/emulator.log\n' "$FITNESS_AVD" "$fitness_pid"
fi
for ((fitness_attempt=0; fitness_attempt<180; fitness_attempt++)); do
  fitness_boot="$("$FITNESS_ADB" -s "$fitness_serial" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r' || true)"
  if [[ "$fitness_boot" == 1 ]]; then
    printf 'Android ready: %s\nRun app: bin/run.sh %s\nTest: bin/integration-test.sh %s\n' "$fitness_serial" "$fitness_serial" "$fitness_serial"
    exit 0
  fi
  if [[ -n "${fitness_pid:-}" ]] && ! kill -0 "$fitness_pid" 2>/dev/null; then
    tail -n 25 "$FITNESS_ROOT/.local/emulator.log" >&2
    fitness_fail 'The emulator exited during boot.'
  fi
  sleep 1
done
fitness_fail 'Android did not finish booting within 180 s. Check .local/emulator.log; its data has not been erased.'
