#!/bin/bash
set -e
cd "$(dirname "$0")"

# sg picks up Docker group membership when the login session has not refreshed.
run_docker() {
    sg docker -c "docker $*"
}

hour=$(TZ=Asia/Kolkata date +%H)
state=$(run_docker inspect -f '{{.State.Running}}' assignment1-website)

case "$hour" in
    10|11)
        cp website/happy.html html/index.html
        if [ "$state" = false ]; then
            run_docker start assignment1-website
        fi
        echo "$(date '+%F %T') Happy website available"
        ;;
    16|17)
        cp website/divyam.html html/index.html
        if [ "$state" = false ]; then
            run_docker start assignment1-website
        fi
        echo "$(date '+%F %T') Divyam website available"
        ;;
    *)
        if [ "$state" = true ]; then
            run_docker stop assignment1-website
        fi
        echo "$(date '+%F %T') Website stopped outside allowed hours"
        ;;
esac
