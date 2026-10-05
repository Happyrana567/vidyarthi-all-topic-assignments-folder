#!/bin/bash
set -eu
sed -i 's/<head><title>/<head><meta charset="UTF-8"><title>/' /opt/aws35/render.py
systemctl restart aws35-backend
for attempt in $(seq 1 30); do
  if python3 /opt/aws35/render.py; then break; fi
  sleep 5
done
systemctl restart nginx
