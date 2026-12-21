#!/usr/bin/env bash
# autostart.sh - start audio, Waybar, Mako, polkit agent and wallpaper.

set -uo pipefail

mango_dir="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

# --- Volume / audio ---
# PipeWire is managed by systemd user services; start them if not already running.
if command -v systemctl >/dev/null 2>&1; then
    systemctl --user start pipewire.socket pipewire-pulse.socket wireplumber 2>/dev/null || true
fi

# Wait for the default sink, then set a comfortable starting volume.
for _ in {1..20}; do
    pactl info >/dev/null 2>&1 && break
    sleep 0.25
done
pactl set-sink-mute @DEFAULT_SINK@ 0 2>/dev/null || true
pactl set-sink-volume @DEFAULT_SINK@ 50% 2>/dev/null || true

# --- Waybar ---
# Replace any plain/default bar with the Mango-configured one.
pkill -x waybar 2>/dev/null || true
sleep 0.3
nohup waybar -c "$mango_dir/waybar/config" \
    -s "$mango_dir/waybar/style.css" >/dev/null 2>&1 &

# --- Mako ---
pgrep -x mako >/dev/null 2>&1 || \
    nohup mako -c "$mango_dir/mako/config" >/dev/null 2>&1 &

# --- Polkit agent ---
# polkit-gnome is not installed here; use the available MATE agent.
pgrep -f polkit-mate-authentication-agent-1 >/dev/null 2>&1 || \
    nohup /usr/lib/mate-polkit/polkit-mate-authentication-agent-1 >/dev/null 2>&1 &

# --- Wallpaper ---
pkill -x swaybg 2>/dev/null || true
nohup swaybg -i "$HOME/Pictures/Wallpapers/Naughty Dog.jpg" \
    -m fill -o '*' >/dev/null 2>&1 &
