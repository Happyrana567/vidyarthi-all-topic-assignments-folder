#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose up -d --wait mysql elasticsearch
docker compose exec -T elasticsearch sh -s <<'INIT'
set -e
if ! curl -fsS http://localhost:9200/employee-management >/dev/null; then
  curl -fsS -X PUT http://localhost:9200/employee-management -H 'Content-Type: application/json' -d '{"settings":{"number_of_shards":1,"number_of_replicas":0}}'
fi
INIT
docker compose up -d --wait
