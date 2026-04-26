#!/usr/bin/env bash
# smoke-test.sh — Validates the GREEN service is responding correctly
# Usage: ./scripts/smoke-test.sh <service_url>

set -euo pipefail

SERVICE_URL="${1:?Usage: smoke-test.sh <service_url>}"
MAX_ATTEMPTS=10
SLEEP_BETWEEN=10
PASS=0

echo "============================================"
echo " Smoke Test — Target: ${SERVICE_URL}"
echo "============================================"

for i in $(seq 1 $MAX_ATTEMPTS); do
    echo "[Attempt ${i}/${MAX_ATTEMPTS}] Checking ${SERVICE_URL}/health ..."

    HTTP_STATUS=$(curl --silent --output /dev/null \
        --write-out "%{http_code}" \
        --max-time 10 \
        "${SERVICE_URL}/health" || echo "000")

    if [ "${HTTP_STATUS}" = "200" ]; then
        echo "  ✅ Health check passed (HTTP ${HTTP_STATUS})"
        PASS=$((PASS + 1))
    else
        echo "  ❌ Health check failed (HTTP ${HTTP_STATUS})"
    fi

    sleep ${SLEEP_BETWEEN}
done

# Also verify root endpoint returns correct JSON
echo ""
echo "Validating root endpoint response..."
BODY=$(curl --silent --max-time 10 "${SERVICE_URL}/")
echo "  Response: ${BODY}"

if echo "${BODY}" | grep -q '"status"'; then
    echo "  ✅ Root endpoint valid"
else
    echo "  ❌ Root endpoint returned unexpected payload"
    exit 1
fi

echo ""
echo "Smoke test result: ${PASS}/${MAX_ATTEMPTS} health checks passed."
if [ "${PASS}" -lt "8" ]; then
    echo "❌ Too many failures — blocking deployment."
    exit 1
fi

echo "✅ Smoke tests passed. Safe to shift traffic."
