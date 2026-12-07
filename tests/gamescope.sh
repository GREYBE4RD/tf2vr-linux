#!/usr/bin/env bash
# Test the real Gamescope selection functions without touching host packages.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Source only the two functions; do not run the installer.
source <(sed -n '/^install_gamescope() {/,/^install_launcher() {/p' install.sh | sed '$d')

run_case() (
  local scenario=$1 input=$2 expected=$3 expected_calls=$4 expected_warns=$5
  CONF="$tmp/$scenario/paths.env"
  mkdir -p "${CONF%/*}"
  OPT_GAMESCOPE=""
  calls=0 warns=0
  warn() { warns=$((warns + 1)); echo "$1"; }
  # Simulate a terminal, and prevent any access to real package managers.
  function [ {
    if [[ $# == 3 && $1 == -t ]]; then
      [[ $scenario != noninteractive ]]
    else
      builtin [ "$@"
    fi
  }
  id() { echo 1000; }
  sudo() { "$@"; }
  pacman() {
    calls=$((calls + 1))
    [[ "$*" == "-S --needed gamescope" ]] || return 99
    case "$scenario" in
      success) gamescope() { :; }; return 0 ;;
      *) return 1 ;;
    esac
  }
  case "$scenario" in
    installed|disabled|enable_again) gamescope() { :; } ;;
    unsupported) unset -f pacman ;;
    no_sudo) unset -f sudo ;;
  esac
  case "$scenario" in
    disabled|enable_again|saved_off) echo off > "${CONF%/*}/gamescope" ;;
  esac
  PATH=/nonexistent
  choose_gamescope <<< "$input"
  [[ "$GAMESCOPE_MODE" == "$expected" ]]
  [[ "$calls" == "$expected_calls" ]]
  [[ "$warns" == "$expected_warns" ]]
  echo "PASS: $scenario"
)

run_case installed '' auto 0 0
run_case disabled '' off 0 0
run_case enable_again '1' auto 0 0
run_case saved_off '' off 0 0
run_case declined 'n' auto 0 1
run_case invalid_then_declined $'invalid\nn' auto 0 1
run_case success $'y\n1' auto 1 0
run_case failure 'y' auto 1 2
run_case unsupported 'y' auto 0 2
run_case no_sudo 'y' auto 0 2
run_case noninteractive '' auto 0 1
