#!/usr/bin/env bash
set -euo pipefail

home="${HOME:?HOME is not set}"
class="arch-screensaver"
preview="$home/.local/share/arch-screensaver/preview.sh"

mapfile -t monitors < <(hyprctl monitors -j | jq -r '.[].name')
if ((${#monitors[@]} == 0)); then
  exit 0
fi

original_monitor="$(hyprctl monitors -j | jq -r '.[] | select(.focused == true) | .name' | head -n1)"

for monitor in "${monitors[@]}"; do
  previous_count="$(hyprctl clients -j | jq --arg class "$class" '[.[] | select(.class == $class)] | length')"
  hyprctl eval "hl.dispatch(hl.dsp.focus({ monitor = \"$monitor\" }))" >/dev/null
  uwsm-app -- alacritty --class "$class" \
    -o 'window.startup_mode="Fullscreen"' \
    -e "$preview" &

  # Wait for this terminal to register before focusing the next monitor.
  for _ in {1..50}; do
    current_count="$(hyprctl clients -j | jq --arg class "$class" '[.[] | select(.class == $class)] | length')"
    if ((current_count > previous_count)); then
      break
    fi
    sleep 0.1
  done
done

if [[ -n "$original_monitor" ]]; then
  hyprctl eval "hl.dispatch(hl.dsp.focus({ monitor = \"$original_monitor\" }))" >/dev/null
fi

# Focusing another monitor warps the cursor in this setup. Set the baseline
# after monitor placement so that only real pointer movement dismisses it.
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
