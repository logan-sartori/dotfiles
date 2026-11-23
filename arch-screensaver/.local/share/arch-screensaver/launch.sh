#!/usr/bin/env bash
set -euo pipefail

home="${HOME:?HOME is not set}"
class="arch-screensaver"
preview="$home/.local/share/arch-screensaver/preview.sh"
runtime_dir="${XDG_RUNTIME_DIR:-/tmp}"
startup_marker="$runtime_dir/arch-screensaver-startup"

mapfile -t monitors < <(hyprctl monitors -j | jq -r '.[].name')
if ((${#monitors[@]} == 0)); then
  exit 0
fi

session_dir="$(mktemp -d "$runtime_dir/arch-screensaver.XXXXXX")"
barrier="$session_dir/ready"
seed="$(od -An -N4 -tu4 /dev/urandom | tr -d '[:space:]')"
started_ms="$(date +%s%3N)"
printf '%s\n' "$started_ms" > "$startup_marker"
cursor_was_invisible="$(hyprctl getoption cursor:invisible -j | jq -r '.bool')"
initial_cursor=""
restore_cursor() {
  hyprctl eval "hl.config({ cursor = { invisible = $cursor_was_invisible } })" >/dev/null 2>&1 \
    || hyprctl keyword cursor:invisible "$cursor_was_invisible" >/dev/null 2>&1 \
    || true
}
cleanup() {
  restore_cursor
  rm -f -- "$barrier"
  rmdir -- "$session_dir" 2>/dev/null || true
  if [[ -r "$startup_marker" ]] && [[ "$(cat "$startup_marker")" == "$started_ms" ]]; then
    rm -f -- "$startup_marker"
  fi
}
trap cleanup EXIT

for monitor in "${monitors[@]}"; do
  title="ArchSaver $monitor"
  previous_count="$(hyprctl clients -j | jq --arg title "$title" '[.[] | select(.title == $title)] | length')"
  uwsm-app -- alacritty --class "$class" \
    --title "$title" \
    -o 'window.startup_mode="Fullscreen"' \
    -o 'colors.primary.background="#000000"' \
    -o 'window.opacity=1.0' \
    -e "$preview" --seed "$seed" --barrier "$barrier" &

  # Wait for this terminal to register before launching the next monitor.
  for _ in {1..50}; do
    current_count="$(hyprctl clients -j | jq --arg title "$title" '[.[] | select(.title == $title)] | length')"
    if ((current_count > previous_count)); then
      break
    fi
    sleep 0.1
  done
done

# Hide the compositor cursor while the saver is active. The EXIT trap restores
# its previous setting when the windows close or this launcher exits.
hyprctl eval 'hl.config({ cursor = { invisible = true } })' >/dev/null 2>&1 \
  || hyprctl keyword cursor:invisible true >/dev/null 2>&1

# Release both terminals only after they're created, so their seeded effects
# start together. Window rules place them silently without cursor warps.
initial_cursor="$(hyprctl cursorpos)"
touch "$barrier"

# Poll pointer position because a fullscreen terminal doesn't receive mouse
# movement as terminal input. hypridle's resume action remains a second path.
while :; do
  running_count="$(hyprctl clients -j | jq --arg class "$class" '[.[] | select(.class == $class)] | length')"
  if ((running_count == 0)); then
    exit 0
  fi
  current_cursor="$(hyprctl cursorpos)"
  if [[ "$current_cursor" != "$initial_cursor" ]]; then
    "$home/.local/share/arch-screensaver/dismiss.sh" --force
    exit 0
  fi
  sleep 0.1
done
