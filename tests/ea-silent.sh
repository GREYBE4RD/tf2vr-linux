#!/usr/bin/env bash
# Test the launcher option parser and opt-in EA app arguments without starting Wine.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

options=$(sed -n '/^# Parse launcher options before passing the remaining arguments to the game\./,/^LOG_DIR=/p' tf2vr | sed '$d')
ea_args=$(sed -n '/^EA_ARGS=()/,/^EA_VR_LOG=/p' tf2vr | sed '$d')
[ -n "$options" ] && [ -n "$ea_args" ] || { echo "Launcher option blocks not found" >&2; exit 1; }
grep -Fq '"$PROTON_BIN" run "$EA_EXE" "${EA_ARGS[@]}" >"$EA_VR_LOG" 2>&1 &' tf2vr

test_case() (
  local expected=$1 expected_game_args=$2 original
  shift 2
  original="$*"
  # Source the exact option parser and EA arguments from the launcher.
  # shellcheck disable=SC1090
  source <(printf '%s\n' "$options")
  # shellcheck disable=SC1090
  source <(printf '%s\n' "$ea_args")
  [[ "$EA_SILENT" == "$expected" ]]
  [[ "$*" == "$expected_game_args" ]]
  [[ "${ORIGINAL_ARGS[*]}" == "$original" ]]
  if [[ "$expected" == 1 ]]; then
    [[ "${EA_ARGS[*]}" == '-silent -mode=razor' ]]
  else
    [[ "${#EA_ARGS[@]}" == 0 ]]
  fi
)

test_case 0 '+map sp_crashsite' +map sp_crashsite
test_case 1 '+map sp_crashsite' --ea-silent +map sp_crashsite
test_case 1 '' --ea-silent
test_case 1 '+map sp_crashsite' --no-gamescope --ea-silent --proton-log +map sp_crashsite
test_case 0 '--ea-silent' -- --ea-silent

echo "PASS: EA silent mode is opt-in; original options and game arguments are preserved"
