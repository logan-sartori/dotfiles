#!/usr/bin/env bash
set -euo pipefail

home="${HOME:?HOME is not set}"
class="arch-screensaver"
preview="$home/.local/share/arch-screensaver/preview.sh"

mapfile -t monitors < <(hyprctl monitors -j | jq -r '.[].name')
if ((${#monitors[@]} == 0)); then
  exit 0
fi

cursor_was_invisible="$(hyprctl getoption cursor:invisible -j | jq -r '.bool')"
restore_cursor() {
  hyprctl eval "hl.config({ cursor = { invisible = $cursor_was_invisible } })" >/dev/null 2>&1 \
    || hyprctl keyword cursor:invisible "$cursor_was_invisible" >/dev/null 2>&1 \
    || true
}
trap restore_cursor EXIT

for monitor in "${monitors[@]}"; do
  title="ArchSaver $monitor"
  previous_count="$(hyprctl clients -j | jq --arg title "$title" '[.[] | select(.title == $title)] | length')"
  uwsm-app -- alacritty --class "$class" \
    --title "$title" \
    -o 'window.startup_mode="Fullscreen"' \
    -e "$preview" &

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

# Window rules place both terminals silently, without focus or cursor warps.
# Capture the pointer only after the windows are up to ignore startup effects.
initial_cursor="$(hyprctl cursorpos)"

# Poll pointer position because a fullscreen terminal doesn't receive mouse
# movement as terminal input. hypridle's resume action remains a second path.
while :; do
  running_count="$(hyprctl clients -j | jq --arg class "$class" '[.[] | select(.class == $class)] | length')"
  if ((running_count == 0)); then
    exit 0
  fi
  current_cursor="$(hyprctl cursorpos)"
  if [[ "$current_cursor" != "$initial_cursor" ]]; then
    "$home/.local/share/arch-screensaver/dismiss.sh"
    exit 0
  fi
  sleep 0.1
done
