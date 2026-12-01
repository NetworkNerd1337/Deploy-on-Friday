#!/usr/bin/env bash
# health-gate.sh — refuse to proceed until a health endpoint answers ok.
#
# Usage:
#   bash health-gate.sh [url] [tries]
#
# Defaults: http://127.0.0.1:80/health, 12 tries, 5 seconds apart.
# Exits 0 when the endpoint answers, 1 when it never does. Use it before
# every switch: a deploy that fails its health check never gets traffic.

set -u

URL=${1:-http://127.0.0.1:80/health}
TRIES=${2:-12}

for i in $(seq 1 "$TRIES"); do
    if curl -fsS "$URL" >/dev/null 2>&1; then
        echo "Healthy: $URL"
        exit 0
    fi
    echo "Waiting for $URL ($i/$TRIES)..."
    sleep 5
done

echo "Unhealthy after $TRIES tries: $URL" >&2
exit 1
