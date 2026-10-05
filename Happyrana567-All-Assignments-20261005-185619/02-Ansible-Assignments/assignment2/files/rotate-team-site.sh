#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="/var/lib/team-site/current"
APACHE_CONF="/etc/apache2/sites-available/team-assignment2.conf"

mkdir -p "$(dirname "$STATE_FILE")"
CURRENT="$(cat "$STATE_FILE" 2>/dev/null || echo heena)"

if [[ "$CURRENT" == "heena" ]]; then
    NEXT="tanya"
    ROOT="/var/www/tanya"
else
    NEXT="heena"
    ROOT="/var/www/heena"
fi

sed -i -E "s#DocumentRoot /var/www/(tanya|heena)#DocumentRoot ${ROOT}#" "$APACHE_CONF"
sed -i -E "s#<Directory /var/www/(tanya|heena)>#<Directory ${ROOT}>#" "$APACHE_CONF"

echo "$NEXT" > "$STATE_FILE"
apache2ctl configtest
systemctl reload apache2
