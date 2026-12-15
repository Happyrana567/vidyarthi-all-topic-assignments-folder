#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for image in happy/ot-attendance:assignment4 happy/ot-employee:assignment4 happy/ot-salary:assignment4 happy/ot-frontend:assignment4 happy/ot-webserver:assignment4 mysql:8.4 docker.elastic.co/elasticsearch/elasticsearch:8.4.3; do
  minikube image load "$image"
done
minikube kubectl -- apply -f manifests/
minikube kubectl -- wait -n ot-assignment5 --for=condition=Ready pod --all --timeout=600s
