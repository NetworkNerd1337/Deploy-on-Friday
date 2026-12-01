#!/usr/bin/env bash
# switch.sh — move all proxy traffic to blue or green.
#
# Usage:
#   bash switch.sh blue
#   bash switch.sh green
#
# Rewrites the upstream server line in nginx.conf and reloads nginx.
# No container is rebuilt or restarted. Gate the target first with
# health-gate.sh — this script does not check health itself.

set -eu

TARGET=${1:?usage: bash switch.sh blue|green}
CONF=nginx.conf

case "$TARGET" in
    blue)
        sed -i 's/server green:5000;/server blue:5000;/' "$CONF"
        ;;
    green)
        sed -i 's/server blue:5000;/server green:5000;/' "$CONF"
        ;;
    *)
        echo "usage: bash switch.sh blue|green" >&2
        exit 1
        ;;
esac

docker compose exec proxy nginx -s reload
echo "Traffic now goes to $TARGET."
