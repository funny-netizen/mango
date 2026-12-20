#!/usr/bin/env bash
# Click handler for Waybar custom/network.

set -uo pipefail

kitty_conf="$HOME/.config/mango/kitty/kitty.conf"

if systemctl is-active --quiet NetworkManager 2>/dev/null; then
    if command -v nm-connection-editor >/dev/null 2>&1; then
        exec nm-connection-editor
    fi
    exec kitty -c "$kitty_conf" --hold -e bash -c \
        'nmcli device status; echo; nmcli connection show --active'
fi

backend="manual"
if systemctl is-active --quiet dhcpcd 2>/dev/null; then
    backend="dhcpcd"
fi

exec kitty -c "$kitty_conf" --hold -e bash -c \
    "echo \"Backend: $backend\"; echo; ip -br addr; echo; ip route; echo; printf \"DNS:\n\"; grep -v '^#' /etc/resolv.conf 2>/dev/null"
