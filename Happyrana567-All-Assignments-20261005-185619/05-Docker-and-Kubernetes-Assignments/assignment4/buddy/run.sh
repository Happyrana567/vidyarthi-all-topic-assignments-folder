#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sha256sum -c images.sha256
docker load -i images.tar.gz
bash scripts/start.sh
