#!/usr/bin/env bash
set -euo pipefail

INVENTORY="$1"
GROUP="$2"
shift 2

for host in $(ansible "$GROUP" -i "$INVENTORY" --list-hosts | awk 'NR > 1 {print $1}'); do
    echo "===== Processing $host ====="
    ansible "$host" -i "$INVENTORY" "$@"
done
