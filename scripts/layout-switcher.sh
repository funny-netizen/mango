#!/usr/bin/env bash
# Super+l — pick a Mango layout with Wofi, then apply it to the focused monitor.
set -euo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

command -v wofi >/dev/null 2>&1 || { echo "wofi is not installed" >&2; exit 1; }

layouts_json="$(mmsg get layouts 2>/dev/null || true)"
mapfile -t names < <(jq -r '.layouts[]? | .name' <<<"$layouts_json" 2>/dev/null | sort)
((${#names[@]})) || { echo "no layouts reported by mmsg" >&2; exit 1; }

# symbol -> name, used to mark the layout currently in use.
declare -A name_of_symbol=()
while IFS=$'\t' read -r symbol name; do
    [[ -n "$symbol" && -n "$name" ]] && name_of_symbol["$symbol"]="$name"
done < <(jq -r '.layouts[]? | [.symbol, .name] | @tsv' <<<"$layouts_json" 2>/dev/null)

current_symbol="$(mmsg get all-monitors 2>/dev/null \
    | jq -r '.monitors // [] | (map(select(.active == true))[0] // .[0] // empty) | .layout_symbol // empty' 2>/dev/null)" || current_symbol=""
current="${name_of_symbol[$current_symbol]:-}"

# name -> Nerd Font codepoint, same icons as scripts/layout-icon.sh.
declare -A icons=(
    [tile]=f056d
    [scroller]=f056c
    [grid]=f0570
    [monocle]=f05af
    [deck]=f0638
    [center_tile]=ebf7
    [right_tile]=ebf4
    [vertical_scroller]=f0575
    [vertical_tile]=f056a
    [vertical_grid]=f0573
    [vertical_deck]=f0328
    [dwindle]=f0574
    [fair]=f01fc
    [vertical_fair]=f1963
)

# Short definition shown in the second column (nf-cod-layout is the fallback
# icon for any layout not in the table above).
declare -A desc=(
    [tile]="Master left, stack right"
    [scroller]="Master + scroll stack"
    [grid]="Equal cells in a grid"
    [monocle]="One maximized window"
    [deck]="Cards, focused on top"
    [center_tile]="Master center, sides"
    [right_tile]="Master right, stack left"
    [vertical_scroller]="Top master, scroll stack"
    [vertical_tile]="Master top, stack below"
    [vertical_grid]="Master row, grid below"
    [vertical_deck]="Cards under the master"
    [dwindle]="Recursive binary splits"
    [fair]="Tile with equal widths"
    [vertical_fair]="Equal split, master top"
)

glyph() {
    local hex="${icons[$1]:-ebeb}" # nf-cod-layout fallback
    printf '%b' "\\U$(printf '%08x' "$((16#$hex))")"
}

# One entry per line: <icon>  <name padded><tab><definition>  (current)
# Padding keeps the definition column aligned whatever GTK does with the tab.
options=()
for name in "${names[@]}"; do
    suffix=""
    [[ "$name" == "$current" ]] && suffix="  (current)"
    options+=("$(glyph "$name")  $(printf '%-18s' "$name")"$'\t'"${desc[$name]:-Mango layout}${suffix}")
done

selected="$(printf '%s\n' "${options[@]}" \
    | wofi --dmenu --prompt "Layout" \
        --conf "$mango_dir/wofi/config" \
        --style "$mango_dir/wofi/style.css")" || exit 0

# Ignore an empty selection (Wofi cancelled). GTK may render the tab as a
# space, so read the second token (icon, name, definition) either way.
line="${selected%%$'\t'*}"
read -r _ selected _ <<<"$line"
[[ -n "$selected" ]] || exit 0

exec mmsg dispatch "setlayout,${selected}"
