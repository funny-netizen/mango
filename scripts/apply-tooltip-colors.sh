#!/usr/bin/env bash
# apply-tooltip-colors.sh - recolor Waybar tooltip markup from the active theme.
#
# waybar/config carries invisible <!--TT_*--> markers next to each colored
# span. Only the color directly preceding a marker is replaced, so the script
# is idempotent and waybar/config stays valid/runnable between theme changes.
# Called by scripts/apply-theme.sh after it updates themes/current.env.
set -euo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
config="$mango_dir/waybar/config"
theme_file="$mango_dir/themes/current.env"

theme="$(grep -m1 '^THEME=' "$theme_file" 2>/dev/null | cut -d= -f2 | tr -d '[:space:]' || true)"
if [[ ! "$theme" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "invalid or missing THEME in $theme_file" >&2
    exit 1
fi

palette="$mango_dir/themes/$theme/palette.env"
if [[ ! -f "$palette" ]]; then
    echo "palette not found: $palette" >&2
    exit 1
fi
if [[ ! -f "$config" ]]; then
    echo "waybar config not found: $config" >&2
    exit 1
fi

# shellcheck source=/dev/null
set -a
. "$palette"
set +a

# Themes that only define core aliases fall back to ACCENT/FG.
title="${PURPLE:-${ACCENT:-}}"
label="${CYAN:-${ACCENT:-}}"
today_bg="${BLUE:-${ACCENT:-}}"
text="${FG2:-${FG:-}}"
today_fg="${BG:-}"

for pair in "title:$title" "label:$label" "today-bg:$today_bg" "text:$text" "today-fg:$today_fg"; do
    name="${pair%%:*}"
    value="${pair#*:}"
    if [[ ! "$value" =~ ^#[0-9a-fA-F]{6}$ ]]; then
        echo "theme $theme has no usable color for $name (got: ${value:-empty})" >&2
        exit 1
    fi
done

perl -0pi \
    -e "s/(color=')#[0-9a-fA-F]{6}('(?:(?!<!--).)*<!--TT_TITLE-->)/\$1$title\$2/g;" \
    -e "s/(color=')#[0-9a-fA-F]{6}('(?:(?!<!--).)*<!--TT_LABEL-->)/\$1$label\$2/g;" \
    -e "s/(color=')#[0-9a-fA-F]{6}('(?:(?!<!--).)*<!--TT_FG-->)/\$1$text\$2/g;" \
    -e "s/(color=')#[0-9a-fA-F]{6}(' background=')#[0-9a-fA-F]{6}('(?:(?!<!--).)*<!--TT_TODAY-->)/\$1$today_fg\$2$today_bg\$3/g" \
    "$config"

echo "tooltip colors applied from theme: $theme"
