#!/usr/bin/env bash
# Volume control with notification (progress-bar style) for MangoWM.
# Notifications are handled by Mako.
# Usage: volume.sh [up|down|mute|toggle|get]

set -uo pipefail

STEP=5
TIMEOUT=2000

command -v pactl >/dev/null 2>&1 || { echo "pactl not found" >&2; exit 1; }

get_volume() {
    local vol
    vol="$(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null |
        grep -Po '[0-9]{1,3}(?=%)' | head -1)"
    [[ "$vol" =~ ^[0-9]+$ ]] || vol=0
    printf '%s\n' "$vol"
}

get_muted() {
    local muted
    muted="$(pactl get-sink-mute @DEFAULT_SINK@ 2>/dev/null |
        grep -Po '(?<=Mute: )(yes|no)' | head -1)"
    printf '%s\n' "${muted:-no}"
}

mode="${1:-toggle}"

case "$mode" in
    up)
        pactl set-sink-mute @DEFAULT_SINK@ 0 || true
        vol="$(get_volume)"
        if (( vol + STEP > 100 )); then
            pactl set-sink-volume @DEFAULT_SINK@ 100%
        else
            pactl set-sink-volume @DEFAULT_SINK@ "+${STEP}%"
        fi
        ;;
    down)
        pactl set-sink-mute @DEFAULT_SINK@ 0 || true
        pactl set-sink-volume @DEFAULT_SINK@ "-${STEP}%"
        ;;
    mute|toggle)
        pactl set-sink-mute @DEFAULT_SINK@ toggle
        ;;
    get)
        ;;
    *)
        echo "Unknown mode: $mode (use up|down|mute|toggle|get)" >&2
        exit 2
        ;;
esac

vol="$(get_volume)"
muted="$(get_muted)"

summary="Volume"
[[ "$muted" == "yes" ]] && summary="Volume — Muted"

if command -v notify-send >/dev/null 2>&1; then
    notify-send -t "$TIMEOUT" "$summary" "${vol}%" \
        -h string:x-dunst-stack-tag:volume \
        -h int:value:"$vol" \
        -h string:x-canonical-private-synchronous:volume
fi
