#!/usr/bin/env bash

set -e

CURRENT="$HOME/Pictures/wallpapers/current"
ln -sf "$(realpath "$1")" "$CURRENT"

pkill -x hyprpaper || true
hyprpaper >/dev/null 2>&1 &
sleep 0.1

hyprctl hyprpaper preload "$CURRENT" >/dev/null 2>&1 || true
hyprctl hyprpaper wallpaper ",$CURRENT" >/dev/null 2>&1 || true

notify-send "Wallpaper set"
