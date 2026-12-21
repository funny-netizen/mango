#!/usr/bin/env bash
# vram-usage.sh - NVIDIA VRAM usage percentage for Waybar.

set -uo pipefail

if ! command -v nvidia-smi >/dev/null 2>&1; then
    echo 0
    exit 0
fi

value=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null | head -n1 | awk -F, '
{
    used=$1
    total=$2
    gsub(/[[:space:]]/, "", used)
    gsub(/[[:space:]]/, "", total)
    if (total > 0)
        printf "%.0f", used * 100 / total
    else
        print 0
}
')

[ -n "$value" ] || value=0
echo "$value"
