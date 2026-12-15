#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# A separate project proves that ONLY these two services run.
docker compose -p ot-attendance-only up -d --wait --scale attendance=1 attendance mysql
docker compose -p ot-attendance-only ps
docker compose -p ot-attendance-only exec -T attendance python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8081/attendance/healthz').read().decode())"
