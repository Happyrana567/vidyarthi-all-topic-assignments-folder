#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for service in attendance employee salary frontend webserver; do
  docker compose -f compose.yaml -f compose.build.yaml build "$service"
done
