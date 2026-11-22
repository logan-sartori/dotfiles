#!/usr/bin/env bash
hyprctl eval 'for _, w in pairs(hl.get_windows()) do if w.class == "arch-screensaver" then hl.dispatch(hl.dsp.window.close({ window = w })) end end' >/dev/null 2>&1
