#!/usr/bin/env bash
# Reset layout tag aktif ke layout default yang didefinisikan di workspaces.conf.
# Mango tidak punya dispatcher "reset layout", jadi resolve default dari tag_rule.
set -euo pipefail

mango_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config="$mango_dir/workspaces.conf"

monitor="$(mmsg get all-monitors | jq -r '.monitors[] | select(.active == true) | .name' | head -1)"
[ -n "$monitor" ] || exit 1

tag="$(mmsg get monitor "$monitor" | jq -r '.active_tags[0] // 1')"

layout="$(sed -n "s/^tag_rule=id:${tag},.*layout_name:\([^,]*\).*/\1/p" "$config" | head -1)"
[ -n "$layout" ] || exit 1

mmsg dispatch "setlayout,${layout}"
