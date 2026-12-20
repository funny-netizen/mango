#!/usr/bin/env bash
# Print the PNG icon path for Mango's current layout symbol, then a tooltip line.
set -uo pipefail

mango_dir="${MANGO_DIR:-$HOME/.config/mango}"
layout_dir="$mango_dir/waybar/layout"

monitors="$(mmsg get all-monitors 2>/dev/null || true)"
symbol="$(
    jq -r '
        .monitors // []
        | (map(select(.active == true))[0] // .[0] // empty)
        | .layout_symbol // empty
    ' <<<"$monitors" 2>/dev/null
)" || symbol=""

# Only known Mango symbols are accepted; never use input as a path fragment.
case "$symbol" in
    T|S|G|M|K|CT|RT|VS|VT|VG|VK|DW|F|VF) ;;
    *) exit 0 ;;
esac

image="$layout_dir/$symbol.png"
[ -f "$image" ] || exit 0

name="$(
    mmsg get layouts 2>/dev/null |
        jq -r --arg symbol "$symbol" \
            '.layouts[]? | select(.symbol == $symbol) | .name' 2>/dev/null |
        head -n 1 |
        tr -cd 'A-Za-z0-9_-'
)" || name=""
[ -n "$name" ] || name="$symbol"

# Waybar image module: first line is the image path, second line is the tooltip.
printf '%s\n' "$image"
printf '<b>%s</b> (%s)\n' "$name" "$symbol"
