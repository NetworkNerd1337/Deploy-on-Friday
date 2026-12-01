#!/usr/bin/env bash
# rollback.sh — send all proxy traffic back to blue and prove it.
#
# Usage:
#   bash rollback.sh
#
# Blue is the known-good copy. This script points the upstream back at
# blue, reloads nginx, then health-gates the proxy itself.

set -eu

sed -i 's/server green:5000;/server blue:5000;/' nginx.conf
docker compose exec proxy nginx -s reload
echo "Rolled back: traffic goes to blue."
bash health-gate.sh http://127.0.0.1:80/health
