#!/usr/bin/env bash
# Waybar custom/network module: detect NetworkManager or dhcpcd and emit JSON.

set -uo pipefail

json() {
    jq -cn --arg text "$1" --arg tooltip "$2" --argjson class "$3" \
        '{text: $text, tooltip: $tooltip, class: $class}'
}

backend=""
if systemctl is-active --quiet NetworkManager 2>/dev/null; then
    backend="NetworkManager"
elif systemctl is-active --quiet dhcpcd 2>/dev/null; then
    backend="dhcpcd"
fi

dev="$(ip -4 route show default 2>/dev/null |
    awk '{for (i = 1; i <= NF; i++) if ($i == "dev") { print $(i + 1); exit }}')"
[ -n "$dev" ] || dev="$(ip -4 -o addr show scope global 2>/dev/null |
    awk '$2 != "lo" && $2 !~ /^(docker|veth|br-|virbr|tun|tap)/ { print $2; exit }')"

if [ -z "$backend" ]; then
    if [ -n "$dev" ]; then
        backend="manual"
    else
        backend="none"
    fi
fi

if [ -z "$dev" ]; then
    json "󰤮" "Tidak ada koneksi (backend: $backend)" '["disconnected"]'
    exit 0
fi

addr="$(ip -4 -o addr show dev "$dev" scope global 2>/dev/null |
    awk '{ print $4; exit }')"
gw="$(ip -4 route show default 2>/dev/null |
    awk '{for (i = 1; i <= NF; i++) if ($i == "via") { print $(i + 1); exit }}')"
oper="$(cat "/sys/class/net/$dev/operstate" 2>/dev/null || true)"

kind="ethernet"
[ -e "/sys/class/net/$dev/wireless" ] && kind="wifi"

ssid=""
if [ "$kind" = "wifi" ]; then
    if [ "$backend" = "NetworkManager" ] && command -v nmcli >/dev/null 2>&1; then
        ssid="$(nmcli -t -f active,ssid device wifi 2>/dev/null |
            awk -F: '$1 == "yes" { print $2; exit }')"
    elif command -v iw >/dev/null 2>&1; then
        ssid="$(iw dev "$dev" link 2>/dev/null |
            sed -n 's/^[[:space:]]*SSID: //p')"
    fi
fi

icon="󰈀"
[ "$kind" = "wifi" ] && icon="󰤨"

if [ "$oper" = "down" ] || [ -z "$addr" ]; then
    icon="󰤮"
    class='["disconnected"]'
else
    class='["connected","'"$kind"'"]'
fi

tooltip="$backend"
[ -n "$ssid" ] && tooltip+=" • $ssid"
tooltip+=$'\n'"$dev"
[ -n "$addr" ] && tooltip+=$'\n'"IPv4 $addr"
[ -n "$gw" ] && tooltip+=$'\n'"Gateway $gw"

json "$icon" "$tooltip" "$class"
