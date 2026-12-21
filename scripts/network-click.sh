#!/usr/bin/env bash
# network-click.sh - Waybar custom/network click handler.
#
# NetworkManager ships a GUI, so open it when that daemon is active. dhcpcd
# has no GUI, so for it (or a plain link with no daemon) the network
# information is shown in a terminal instead.

set -uo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
kitty_conf="$mango_dir/kitty/kitty.conf"

# Same detection order as network-status.sh.
detect_backend() {
    if systemctl is-active --quiet NetworkManager 2>/dev/null; then
        printf 'NetworkManager'
    elif systemctl is-active --quiet dhcpcd 2>/dev/null; then
        printf 'dhcpcd'
    fi
}

# Read-only network summary for backends without a GUI.
show_info() {
    local backend="$1"
    exec kitty -c "$kitty_conf" --class mango-float -T "Network info" --hold -e bash -c '
        echo "Backend: $1"
        echo
        ip -br addr
        echo
        ip route
        echo
        printf "DNS:\n"
        grep -v "^#" /etc/resolv.conf 2>/dev/null
    ' _ "$backend"
}

backend="$(detect_backend)"

if [ "$backend" = "NetworkManager" ]; then
    if command -v nm-connection-editor >/dev/null 2>&1; then
        exec nm-connection-editor
    fi
    # No GUI installed: fall back to the nmcli summary.
    exec kitty -c "$kitty_conf" --class mango-float -T "Network info" --hold -e bash -c '
        nmcli device status
        echo
        nmcli connection show --active
    '
fi

show_info "${backend:-manual}"
