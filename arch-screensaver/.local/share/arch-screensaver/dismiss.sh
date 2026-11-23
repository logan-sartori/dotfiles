#!/usr/bin/env bash
set -u

if [[ "${1:-}" != "--force" ]]; then
  marker="${XDG_RUNTIME_DIR:-/tmp}/arch-screensaver-startup"
  if [[ -r "$marker" ]]; then
    started_ms="$(cat "$marker")"
    now_ms="$(date +%s%3N)"
    if [[ "$started_ms" =~ ^[0-9]+$ ]] && ((now_ms >= started_ms && now_ms - started_ms < 2500)); then
      exit 0
    fi
  fi
fi

hyprctl eval 'for _, w in pairs(hl.get_windows()) do if w.class == "arch-screensaver" then hl.dispatch(hl.dsp.window.close({ window = w })) end end' >/dev/null 2>&1
