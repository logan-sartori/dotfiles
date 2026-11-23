#!/usr/bin/env bash
set -euo pipefail

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

usage() {
  cat <<'EOF'
Usage: ./preview.sh [--once] [--seed NUMBER] [--barrier FILE]

Runs the Arch mark with random TTE effects. A shared seed and barrier let
separate monitor instances begin the same effect together.
EOF
}

once=0
seed=""
barrier=""
while (($#)); do
  case "$1" in
    --once)
      once=1
      shift
      ;;
    --seed)
      [[ $# -ge 2 ]] || { usage; exit 2; }
      seed="$2"
      shift 2
      ;;
    --barrier)
      [[ $# -ge 2 ]] || { usage; exit 2; }
      barrier="$2"
      shift 2
      ;;
    *)
      usage
      exit 2
      ;;
  esac
done

if [[ -n "$seed" && ! "$seed" =~ ^[0-9]+$ ]]; then
  echo "--seed must be an integer" >&2
  exit 2
fi

if [[ -x "$here/venv/bin/tte" ]]; then
  tte_bin="$here/venv/bin/tte"
elif command -v tte >/dev/null 2>&1; then
  tte_bin="$(command -v tte)"
else
  echo "tte was not found. Install it with: python -m pip install terminaltexteffects" >&2
  exit 127
fi

common=(
  --frame-rate 120
  --canvas-width 0
  --canvas-height 0
  --anchor-canvas c
  --anchor-text c
  --terminal-background-color 000000
  --existing-color-handling ignore
  --reuse-canvas
  --no-eol
  --no-color
)

tte_pid=""
cleanup() {
  if [[ -n "$tte_pid" ]] && kill -0 "$tte_pid" 2>/dev/null; then
    kill "$tte_pid" 2>/dev/null || true
    wait "$tte_pid" 2>/dev/null || true
  fi
}
dismiss() {
  "$here/dismiss.sh" --force >/dev/null 2>&1 || true
  exit 0
}
trap cleanup EXIT
trap dismiss INT
trap 'exit 0' HUP TERM

if [[ -n "$barrier" ]]; then
  barrier_dir="${barrier%/*}"
  while [[ ! -e "$barrier" ]]; do
    [[ -d "$barrier_dir" ]] || exit 0
    sleep 0.02
  done
fi

while :; do
  effect_args=(--random-effect)
  if [[ -n "$seed" ]]; then
    effect_args=(--seed "$seed" --random-effect)
    seed=$(((seed + 1) % 2147483647))
    if ((seed == 0)); then
      seed=1
    fi
  fi
  "$tte_bin" "${common[@]}" --input-file "$here/sigil.txt" "${effect_args[@]}" </dev/null &
  tte_pid=$!
  while kill -0 "$tte_pid" 2>/dev/null; do
    if IFS= read -r -s -n 1 -t 0.1 _; then
      dismiss
    fi
  done
  wait "$tte_pid" 2>/dev/null || true
  tte_pid=""
  if (( once )); then
    break
  fi
done
