#!/usr/bin/env bash
# keys.sh - show the MangoWM keybinding list in Wofi (dmenu mode).
# Bound to SUPER+/.
set -uo pipefail

mango_dir="${MANGO_DIR:-$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)}"
bindings_file="$mango_dir/bindings.conf"
wofi_conf="$mango_dir/wofi/config"
wofi_style="$mango_dir/wofi/style.css"

command -v wofi >/dev/null 2>&1 || { echo "wofi is not installed" >&2; exit 1; }

if [[ ! -f "$bindings_file" ]]; then
  echo "bindings.conf not found: $bindings_file" >&2
  exit 1
fi

# Comment lines that document the format, not section titles.
declare -A not_heading=(
  ['Key Bindings']=1
  ['key name refer to `xev` or `wev` command output,']=1
  ['mod keys name: super,ctrl,alt,shift,none']=1
  ['Prefer Super. Alt is used only where no Super binding is assigned.']=1
  ['tagsilent: move client to the tag and not focus it']=1
  ['Alt fallback: no Super binding assigned here.']=1
  ["btn_left and btn_right can't bind none mod key"]=1
)

# Friendly descriptions for fixed commands and actions.
declare -A action_label=(
  ['spawn,bash ${scripts_dir}/reload.sh']='Reload Mango + Waybar'
  ['spawn,bash ${scripts_dir}/theme-switcher.sh']='Pick a theme (Wofi)'
  ['spawn,bash ${scripts_dir}/keys.sh']='Show this keybind list'
  ['spawn,bash ${scripts_dir}/layout-switcher.sh']='Pick a layout (Wofi)'
  ['spawn,bash ${scripts_dir}/reset-layout.sh']='Reset tag to default layout'
  ['spawn,bash ${scripts_dir}/screenshot.sh area']='Region screenshot → Swappy'
  ['spawn,bash ${scripts_dir}/screenshot.sh full']='Full screenshot → Swappy'
  ['spawn,bash ${scripts_dir}/volume.sh up']='Volume up'
  ['spawn,bash ${scripts_dir}/volume.sh down']='Volume down'
  ['spawn,bash ${scripts_dir}/volume.sh mute']='Toggle mute'
  ['spawn,thunar']='Thunar file manager'
  ['spawn,wofi --show drun --conf ${mango_dir}/wofi/config --style ${mango_dir}/wofi/style.css']='Wofi app launcher'
  ['spawn,kitty -c ${mango_dir}/kitty/kitty.conf']='Kitty terminal'
  ['quit']='Quit Mango'
  ['killclient']='Close focused window'
  ['switch_layout']='Cycle layout'
  ['dwindle_toggle_split_direction']='Toggle dwindle split direction'
  ['set_proportion,1.0']='Scroller proportion → 1.0'
  ['switch_proportion_preset']='Cycle scroller proportion'
  ['toggleglobal']='Toggle global (show on all tags)'
  ['togglefloating']='Toggle floating'
  ['togglemaximizescreen']='Toggle maximize'
  ['togglemaximizescreen,0']='Toggle maximize'
  ['togglefullscreen']='Toggle fullscreen'
  ['togglefakefullscreen']='Toggle fake fullscreen'
  ['minimized']='Minimize window'
  ['restore_minimized']='Restore minimized'
  ['toggleoverlay']='Toggle overlay'
  ['toggle_scratchpad']='Toggle scratchpad'
  ['togglegaps']='Toggle gaps'
  ['incgaps,3']='Gaps +3 px'
  ['incgaps,-3']='Gaps −3 px'
  ['overcircle,next']='Cycle overview selection'
  ['toggleworkspaceoverview,all']='Toggle workspace overview'
  ['enterworkspaceoverview']='Enter workspace overview'
  ['leaveworkspaceoverview']='Leave workspace overview'
  ['moveresize,curmove']='Drag window to move'
  ['moveresize,curresize']='Drag window to resize'
)

describe() {
  local action="$1"
  local dir

  if [[ "$action" =~ ^(view|tag),([0-9]),0$ ]]; then
    [[ "${BASH_REMATCH[1]}" == view ]] \
      && printf 'View tag %s\n' "${BASH_REMATCH[2]}" \
      || printf 'Move window to tag %s\n' "${BASH_REMATCH[2]}"
    return
  fi

  case "$action" in
    focusdir,*)          printf 'Focus window %s\n' "${action#focusdir,}"; return ;;
    move_client,*)       printf 'Move window %s\n' "${action#move_client,}"; return ;;
    viewtoleft_have_client*|viewprev_have_client*)
                         printf 'Previous occupied tag\n'; return ;;
    viewtoright_have_client*|viewnext_have_client*)
                         printf 'Next occupied tag\n'; return ;;
    tagtoleft*)          printf 'Move to previous tag\n'; return ;;
    tagtoright*)         printf 'Move to next tag\n'; return ;;
    focusmon,*)          printf 'Focus %s monitor\n' "${action#focusmon,}"; return ;;
    tagmon,*)            printf 'Move window to %s monitor\n' "${action#tagmon,}"; return ;;
    resizewin,*)         printf 'Resize window by 50 px\n'; return ;;
    movewin,*)           printf 'Move floating window by 50 px\n'; return ;;
    scroller_stack,*)    printf 'Scroller stack %s\n' "${action#scroller_stack,}"; return ;;
  esac

  printf '%s\n' "${action_label[$action]:-$action}"
}

# Pretty key names: SUPER+SHIFT+bracketleft -> Super+Shift+[
pretty_mods() {
  local mods="$1" out="" p
  local -a parts
  IFS='+' read -r -a parts <<<"$mods"
  for p in "${parts[@]}"; do
    p="${p,,}"
    p="${p^}"
    if [[ -n "$out" ]]; then
      out+="+$p"
    else
      out="$p"
    fi
  done
  printf '%s' "$out"
}

pretty_key() {
  case "$1" in
    bracketleft)  printf '[' ;;
    bracketright) printf ']' ;;
    slash)        printf '/' ;;
    SPACE)        printf 'Space' ;;
    UP)           printf 'Up' ;;
    DOWN)         printf 'Down' ;;
    btn_left)     printf 'Left' ;;
    btn_right)    printf 'Right' ;;
    btn_middle)   printf 'Middle' ;;
    *)            printf '%s' "$1" ;;
  esac
}

ellipsize() {
  local text="$1" max="$2"
  ((${#text} <= max)) && { printf '%s' "$text"; return; }
  printf '%s…' "${text:0:max-1}"
}

render() {
  local line type mods key action heading
  local IFS=',' # keep the comma when joining an action's arguments
  local -a f
  while IFS= read -r line; do
    # Section titles from comments, e.g. "# switch layout" -> "── Switch layout ──".
    if [[ "$line" =~ ^[[:space:]]*#[[:space:]]*(.+)$ ]]; then
      heading="${BASH_REMATCH[1]}"
      [[ -n "${not_heading[$heading]:-}" ]] && continue
      printf '── %s ──\n' "${heading^}"
      continue
    fi
    [[ -z "${line// }" ]] && continue
    [[ "$line" =~ ^[[:space:]]*(bind|mousebind|axisbind|gesturebind|keybind)= ]] || continue

    type="${line%%=*}"
    IFS=',' read -r -a f <<< "${line#*=}"
    (( ${#f[@]} < 2 )) && continue

    mods="${f[0]}"
    key="${f[1]}"

    case "$type" in
      mousebind)
        [[ "$mods" == "NONE" || -z "$mods" ]] \
          && key="Mouse $(pretty_key "$key")" \
          || key="Mouse $(pretty_mods "$mods")+$(pretty_key "$key")"
        ;;
      axisbind)
        key="Wheel $(pretty_key "$key")"
        ;;
      gesturebind)
        key="Swipe $(pretty_key "$key") (${f[2]:-?}f)"
        ;;
      *)
        key="$(pretty_key "$key")"
        [[ "$mods" != "NONE" && -n "$mods" ]] && key="$(pretty_mods "$mods")+$key"
        ;;
    esac

    # Gesture binds carry the finger count before the actual action.
    local start=2
    [[ "$type" == gesturebind ]] && start=3
    local -a tail_fields=("${f[@]:$start}")
    action="${tail_fields[*]}"
    [[ "$action" == spawn ]] && action=""
    action="$(describe "$action")"

    printf '%-24s\t%s\n' "$key" "$(ellipsize "$action" 38)"
  done < "$bindings_file"
}

wofi_args=(--dmenu --width 640 --height 700 --prompt "Keybindings  (Super+/)")
[[ -f "$wofi_conf" ]] && wofi_args+=(--conf "$wofi_conf")
[[ -f "$wofi_style" ]] && wofi_args+=(--style "$wofi_style")

render | wofi "${wofi_args[@]}" >/dev/null 2>&1
