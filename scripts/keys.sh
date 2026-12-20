#!/usr/bin/env bash
# Show the MangoWM keybindings list in Wofi (dmenu mode).
# Bound to SUPER+/.
set -uo pipefail

mango_dir="${MANGO_DIR:-$HOME/.config/mango}"
bindings_file="$mango_dir/bindings.conf"
wofi_conf="$mango_dir/wofi/config"
wofi_style="$mango_dir/wofi/style.css"

command -v wofi >/dev/null 2>&1 || { echo "wofi is not installed" >&2; exit 1; }

if [[ ! -f "$bindings_file" ]]; then
  echo "bindings.conf not found: $bindings_file" >&2
  exit 1
fi

# Render "MODS+KEY   action args" lines for wofi --dmenu.
# bind file format: <type>=<MODS>,<KEY>,<ACTION>[,<ARG>...]
render() {
  local line type mods key action i
  local -a f
  while IFS= read -r line; do
    # skip comments and blank lines
    [[ "$line" =~ ^[[:space:]]*# ]] && continue
    [[ -z "${line// }" ]] && continue
    # only real binds (bind/mousebind/axisbind/gesturebind/keybind)
    [[ "$line" =~ ^[[:space:]]*(bind|mousebind|axisbind|gesturebind|keybind)= ]] || continue

    type="${line%%=*}"
    IFS=',' read -r -a f <<< "${line#*=}"
    (( ${#f[@]} < 2 )) && continue

    mods="${f[0]}"
    key="${f[1]}"

    # join remaining fields as the action description
    local -a tail_fields=("${f[@]:2}")
    local tail_str="${tail_fields[*]}"

    case "$type" in
      mousebind)
        [[ "$mods" == "NONE" || -z "$mods" ]] && key="Mouse ${key}" || key="Mouse ${mods}+${key}"
        printf '%-26s %s\n' "$key" "${tail_str:0:55}"
        continue
        ;;
      axisbind)
        [[ "$mods" == "NONE" || -z "$mods" ]] && key="Wheel ${key}" || key="Wheel ${mods}+${key}"
        printf '%-26s %s\n' "$key" "${tail_str:0:55}"
        continue
        ;;
      gesturebind)
        local fingers="${f[2]:-}"
        local gdir
        gdir="$key"
        [[ "$mods" == "NONE" || -z "$mods" || "$mods" == "none" ]] && key="Swipe ${gdir}" || key="Swipe ${mods}+${gdir}"
        [[ -n "$fingers" ]] && key="${key} (${fingers}f)"
        local -a gtail=("${f[@]:3}")
        printf '%-26s %s\n' "$key" "${gtail[*]:0:55}"
        continue
        ;;
    esac

    # bind=MODS,KEY,ACTION[,ARG...] : action = everything after the key
    action="${tail_str}"

    # strip the `spawn` action verb so only the command shows
    if [[ "$action" == "spawn" ]]; then
      action=""
    elif [[ "$action" == spawn\ * ]]; then
      action="${action#spawn }"
    fi

    # combine mods + key; NONE means a bare key (e.g. multimedia / Print)
    if [[ "$mods" == "NONE" || -z "$mods" ]]; then
      key="$key"
    else
      key="$mods+$key"
    fi

    # keep the line readable in the ~500px Wofi window
    action="${action:0:55}"

    printf '%-26s %s\n' "$key" "$action"
  done < "$bindings_file"
}

wofi_args=(--dmenu --width 500 --height 400 --prompt "Key Bindings (SUPER+/)")
[[ -f "$wofi_conf" ]] && wofi_args+=(--conf "$wofi_conf")
[[ -f "$wofi_style" ]] && wofi_args+=(--style "$wofi_style")

render | wofi "${wofi_args[@]}" >/dev/null 2>&1
