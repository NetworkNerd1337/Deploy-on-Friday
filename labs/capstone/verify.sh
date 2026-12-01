#!/usr/bin/env bash
# verify.sh — prove a deployed Friday App is the version you expect.
#
# Usage:
#   bash labs/capstone/verify.sh <base-url> <expected-version>
#
# Example:
#   bash labs/capstone/verify.sh http://127.0.0.1:80 1.1.0
#
# Checks /health (status ok, version matches) and /about (returns 200
# and contains the version). Exits 0 only if every check passes. A failed
# /about check after a rollback is the correct result — it proves the
# feature is really gone.

set -u

BASE_URL=${1:?usage: bash verify.sh <base-url> <expected-version>}
EXPECTED_VERSION=${2:?usage: bash verify.sh <base-url> <expected-version>}

failed=0

health=$(curl -fsS "$BASE_URL/health" 2>/dev/null || true)
case "$health" in
    *"\"status\": \"ok\""*|*"\"status\":\"ok\""* )
        echo "[PASS] /health reports status ok"
        ;;
    *)
        echo "[FAIL] /health did not report status ok: $health"
        failed=1
        ;;
esac

case "$health" in
    *"$EXPECTED_VERSION"*)
        echo "[PASS] /health reports version $EXPECTED_VERSION"
        ;;
    *)
        echo "[FAIL] /health does not report version $EXPECTED_VERSION: $health"
        failed=1
        ;;
esac

about_code=$(curl -s -o /tmp/dof-about.html -w "%{http_code}" "$BASE_URL/about" 2>/dev/null || echo "000")
if [ "$about_code" = "200" ]; then
    echo "[PASS] /about returns 200"
else
    echo "[FAIL] /about returned HTTP $about_code (expected 200)"
    failed=1
fi

if [ "$about_code" = "200" ] && grep -q "$EXPECTED_VERSION" /tmp/dof-about.html; then
    echo "[PASS] /about contains version $EXPECTED_VERSION"
elif [ "$about_code" = "200" ]; then
    echo "[FAIL] /about does not contain version $EXPECTED_VERSION"
    failed=1
fi

if [ "$failed" -eq 0 ]; then
    echo "All checks passed: $BASE_URL is version $EXPECTED_VERSION."
    exit 0
else
    echo "Verification failed for $BASE_URL (expected version $EXPECTED_VERSION)."
    exit 1
fi
