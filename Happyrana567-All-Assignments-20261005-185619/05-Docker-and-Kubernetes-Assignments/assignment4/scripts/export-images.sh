#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p buddy/config buddy/scripts
cp compose.yaml buddy/
cp config/attendance.yaml config/employee.yaml buddy/config/
cp scripts/start.sh buddy/scripts/
cat > buddy/run.sh <<'RUN'
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
sha256sum -c images.sha256
docker load -i images.tar.gz
bash scripts/start.sh
RUN
chmod +x buddy/run.sh
docker save happy/ot-attendance:assignment4 happy/ot-employee:assignment4 happy/ot-salary:assignment4 happy/ot-frontend:assignment4 happy/ot-webserver:assignment4 mysql:8.4 docker.elastic.co/elasticsearch/elasticsearch:8.4.3 | gzip > buddy/images.tar.gz
(cd buddy && sha256sum images.tar.gz > images.sha256)
