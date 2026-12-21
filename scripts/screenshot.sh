#!/usr/bin/env bash
# screenshot.sh - capture a region or the full screen (grim + Swappy).
# Usage: screenshot.sh [area|full]
#   area - select a region with slurp, edit in swappy, save with Ctrl+S.
#          Escape/q quits swappy WITHOUT saving.
#   full - capture every output with grim

set -uo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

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

        if ! grim -g "$geometry" "$tmp"; then
            notify "Screenshot failed" "Could not capture area"
            exit 1
        fi

        # Swappy saves to its configured save_dir on Ctrl+S / Save button.
        # We deliberately do NOT use `-o`, because swappy also writes the
        # `-o` file when you quit with Escape/q -- which would save even on
        # cancel. Without `-o`, Escape/q quits without writing anything.
        # Swappy has no --config flag: it reads $XDG_CONFIG_HOME/swappy/config,
        # so point that at this repo to keep the config local (mango/swappy/config).
        swappy_xdg="$mango_dir"
        swappy_conf="$swappy_xdg/swappy/config"
        save_dir="$dir"
        if [ -f "$swappy_conf" ]; then
            cfg_dir="$(sed -n 's/^[[:space:]]*save_dir[[:space:]]*=[[:space:]]*//p' "$swappy_conf" | head -n1)"
            if [ -n "$cfg_dir" ]; then
                save_dir="${cfg_dir//\$HOME/$HOME}"
                save_dir="${save_dir/#\~/$HOME}"
            fi
        fi
        mkdir -p "$save_dir"
        # Record time so we can tell whether the user actually saved a file.
        start=$(date +%s)

        if ! XDG_CONFIG_HOME="$swappy_xdg" swappy -f "$tmp"; then
            notify "Screenshot failed" "Could not launch Swappy"
            exit 1
        fi

        saved_file="$(find "$save_dir" -maxdepth 1 -type f -name '*.png' \
            -newermt "@$start" -printf '%T@ %p\n' 2>/dev/null \
            | sort -nr | head -n1 | cut -d' ' -f2-)"

        if [ -n "$saved_file" ]; then
            notify "Screenshot saved" "$saved_file"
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
