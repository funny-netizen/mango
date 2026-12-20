#!/usr/bin/env bash
# Reload MangoWM config and restart Waybar.

set -uo pipefail

if command -v mmsg >/dev/null 2>&1; then
    mmsg dispatch reload_config || true
fi

if command -v waybar >/dev/null 2>&1; then
    pkill -x waybar 2>/dev/null || true
    sleep 0.2
    nohup waybar -c "$HOME/.config/mango/waybar/config" \
        -s "$HOME/.config/mango/waybar/style.css" >/dev/null 2>&1 &
fi
