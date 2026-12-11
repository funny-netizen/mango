#!/usr/bin/env bash
# Screenshot helper for MangoWM.
# Usage: screenshot.sh [area|full]
#   area - select a region with slurp, then edit it in swappy
#   full - capture every output with grim

set -uo pipefail

mode="${1:-area}"
dir="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$dir"

notify() {
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -a "Screenshot" "$1" "${2:-}"
    fi
}

timestamp() {
    date +%Y%m%d-%H%M%S
}

case "$mode" in
    area)
        geometry="$(slurp)" || exit 0
        [ -n "$geometry" ] || exit 0

        tmp="$(mktemp --suffix=.png)"
        trap 'rm -f -- "$tmp"' EXIT
        file="$dir/screenshot-$(timestamp).png"

        if ! grim -g "$geometry" "$tmp"; then
            notify "Screenshot failed" "Could not capture area"
            exit 1
        fi

        # swappy writes the edited image to -o when the window is closed.
        if ! swappy -f "$tmp" -o "$file"; then
            notify "Screenshot failed" "Could not launch Swappy"
            exit 1
        fi

        if [ -f "$file" ]; then
            notify "Screenshot saved" "$file"
        else
            notify "Screenshot cancelled" "No file was saved"
        fi
        ;;
    full)
        file="$dir/screenshot-$(timestamp).png"
        if grim "$file"; then
            notify "Screenshot saved" "$file"
        else
            notify "Screenshot failed" "Could not capture screen"
            exit 1
        fi
        ;;
    *)
        echo "Usage: $0 [area|full]" >&2
        exit 2
        ;;
esac
