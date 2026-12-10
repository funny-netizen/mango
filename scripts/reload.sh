#!/usr/bin/env bash
# Reload MangoWM config and restart Waybar.

mmsg dispatch reload_config

pkill -x waybar 2>/dev/null || true

nohup waybar -c "$HOME/.config/mango/waybar/config" \
    -s "$HOME/.config/mango/waybar/style.css" >/dev/null 2>&1 &
