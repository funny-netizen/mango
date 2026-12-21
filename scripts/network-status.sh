#!/usr/bin/env bash
# network-status.sh - Waybar custom/network: icon, tooltip and CSS class.
#
# The backend is detected from the running daemon, so the output adapts
# automatically:
#   NetworkManager - connection details from nmcli
#   dhcpcd         - plain kernel information (ip, resolv.conf)
#   none           - link information only

set -uo pipefail

# Emit one Waybar custom-module JSON line.
json() {
    jq -cn --arg text "$1" --arg tooltip "$2" --argjson class "$3" \
        '{text: $text, tooltip: $tooltip, class: $class}'
}

# Active network backend, empty when neither daemon is running.
detect_backend() {
    if systemctl is-active --quiet NetworkManager 2>/dev/null; then
        printf 'NetworkManager'
    elif systemctl is-active --quiet dhcpcd 2>/dev/null; then
        printf 'dhcpcd'
    fi
}

# Interface carrying the default route, else the first global address.
detect_device() {
    local dev
    dev="$(ip -4 route show default 2>/dev/null |
        awk '{ for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit } }')"
    if [ -z "$dev" ]; then
        dev="$(ip -4 -o addr show scope global 2>/dev/null |
            awk '$2 != "lo" && $2 !~ /^(docker|veth|br-|virbr|tun|tap)/ { print $2; exit }')"
    fi
    printf '%s' "$dev"
}

# Active Wi-Fi SSID, empty when it cannot be determined.
wifi_ssid() {
    local dev="$1" backend="$2"
    if [ "$backend" = "NetworkManager" ] && command -v nmcli >/dev/null 2>&1; then
        nmcli -t -f active,ssid device wifi 2>/dev/null |
            awk -F: '$1 == "yes" { print $2; exit }'
    elif command -v iw >/dev/null 2>&1; then
        iw dev "$dev" link 2>/dev/null | sed -n 's/^[[:space:]]*SSID: //p'
    fi
}

backend="$(detect_backend)"
dev="$(detect_device)"

# Label the backend even when no daemon owns the link.
if [ -z "$backend" ]; then
    if [ -n "$dev" ]; then
        backend="manual"
    else
        backend="none"
    fi
fi

if [ -z "$dev" ]; then
    json "󰤮" "No connection (backend: $backend)" '["disconnected"]'
    exit 0
fi

addr="$(ip -4 -o addr show dev "$dev" scope global 2>/dev/null |
    awk '{ print $4; exit }')"
gw="$(ip -4 route show default 2>/dev/null |
    awk '{ for (i = 1; i <= NF; i++) if ($i == "via") { print $(i + 1); exit } }')"
oper="$(cat "/sys/class/net/$dev/operstate" 2>/dev/null || true)"

kind="ethernet"
[ -e "/sys/class/net/$dev/wireless" ] && kind="wifi"

ssid=""
[ "$kind" = "wifi" ] && ssid="$(wifi_ssid "$dev" "$backend")"

icon="󰈀"
[ "$kind" = "wifi" ] && icon="󰤨"

if [ "$oper" = "down" ] || [ -z "$addr" ]; then
    icon="󰤮"
    class='["disconnected"]'
else
    class="[\"connected\",\"$kind\"]"
fi

tooltip="$backend"
[ -n "$ssid" ] && tooltip+=" • $ssid"
tooltip+=$'\n'"$dev"
[ -n "$addr" ] && tooltip+=$'\n'"IPv4 $addr"
[ -n "$gw" ] && tooltip+=$'\n'"Gateway $gw"

json "$icon" "$tooltip" "$class"
