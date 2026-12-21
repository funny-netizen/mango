#!/usr/bin/env bash
# layout-icon.sh - print Mango's current layout as a Waybar custom-module JSON icon.
set -uo pipefail

monitors="$(mmsg get all-monitors 2>/dev/null || true)"
symbol="$(
    jq -r '
        .monitors // []
        | (map(select(.active == true))[0] // .[0] // empty)
        | .layout_symbol // empty
    ' <<<"$monitors" 2>/dev/null
)" || symbol=""

# Mango layout symbol -> Nerd Font glyph (Material Design Icons / Codicons).
case "$symbol" in
    T)  hex=f056d ;; # view-column
    S)  hex=f056c ;; # view-carousel
    G)  hex=f0570 ;; # view-grid
    M)  hex=f05af ;; # window-maximize
    K)  hex=f0638 ;; # cards
    CT) hex=ebf7  ;; # layout-centered
    RT) hex=ebf4  ;; # layout-sidebar-right
    VS) hex=f0575 ;; # view-stream
    VT) hex=f056a ;; # view-agenda
    VG) hex=f0573 ;; # view-module
    VK) hex=f0328 ;; # layers
    DW) hex=f0574 ;; # view-quilt
    F)  hex=f01fc ;; # equal
    VF) hex=f1963 ;; # align-vertical-distribute
    *) exit 0 ;;
esac

icon="$(printf '%b' "\\U$(printf '%08x' "$((16#$hex))")")"

name="$(
    mmsg get layouts 2>/dev/null |
        jq -r --arg symbol "$symbol" \
            '.layouts[]? | select(.symbol == $symbol) | .name' 2>/dev/null |
        head -n 1 |
        tr -cd 'A-Za-z0-9_-'
)" || name=""
[ -n "$name" ] || name="$symbol"

# Waybar custom module: icon, tooltip and CSS class as JSON.
printf '{"text":"%s","tooltip":"<b>%s</b> (%s)","class":"%s"}\n' \
    "$icon" "$name" "$symbol" "$name"
