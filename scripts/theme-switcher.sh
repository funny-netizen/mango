#!/usr/bin/env bash
# theme-switcher.sh - pick a theme in Wofi and apply it (Super+Shift+t).
set -euo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
scripts_dir="$mango_dir/scripts"
themes_dir="$mango_dir/themes"

command -v wofi >/dev/null 2>&1 || { echo "wofi is not installed" >&2; exit 1; }
[[ -d "$themes_dir" ]] || { echo "themes directory not found: $themes_dir" >&2; exit 1; }

mapfile -t themes < <(find "$themes_dir" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
((${#themes[@]})) || { echo "no themes found in $themes_dir" >&2; exit 1; }

current="$(sed -n 's/^THEME=//p' "$themes_dir/current.env" 2>/dev/null || true)"

options=()
for t in "${themes[@]}"; do
    if [[ "$t" == "$current" ]]; then
        options+=("$t  (current)")
    else
        options+=("$t")
    fi
done

selected="$(printf '%s\n' "${options[@]}" \
    | wofi --dmenu --prompt "Theme" \
        --conf "$mango_dir/wofi/config" \
        --style "$mango_dir/wofi/style.css")" || exit 0

# Drop the "(current)" marker if present, and ignore an empty selection.
selected="${selected%%  *}"
[[ -n "$selected" ]] || exit 0

exec bash "$scripts_dir/apply-theme.sh" "$selected"
