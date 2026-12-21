#!/usr/bin/env bash
# reload.sh - reload the MangoWM config and restart Waybar.

set -uo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

if command -v mmsg >/dev/null 2>&1; then
    mmsg dispatch reload_config || true
fi

if command -v waybar >/dev/null 2>&1; then
    pkill -x waybar 2>/dev/null || true
    sleep 0.2
    nohup waybar -c "$mango_dir/waybar/config" \
        -s "$mango_dir/waybar/style.css" >/dev/null 2>&1 &
fi
