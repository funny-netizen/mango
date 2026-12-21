#!/usr/bin/env bash
# reset-layout.sh - restore the active tag's default layout.
#
# Mango has no "reset layout" dispatcher, so the default layout is read from
# the tag_rule in workspaces.conf.
set -euo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
config="$mango_dir/workspaces.conf"

monitor="$(mmsg get all-monitors | jq -r '.monitors[] | select(.active == true) | .name' | head -n1)"
[ -n "$monitor" ] || exit 1

tag="$(mmsg get monitor "$monitor" | jq -r '.active_tags[0] // 1')"

layout="$(sed -n "s/^tag_rule=id:${tag},.*layout_name:\([^,]*\).*/\1/p" "$config" | head -n1)"
[ -n "$layout" ] || exit 1

mmsg dispatch "setlayout,${layout}"
