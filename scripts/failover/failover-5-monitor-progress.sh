#!/bin/bash

# Step 5 - Monitor Failover Progress
# Polls the shadow link status every 5 seconds until all topics
# reach FAILED_OVER state.

CONTAINER="redpanda-destination-0"
ADMIN="redpanda-destination-0:9644"
SHADOW_LINK="dr-normal-shadow-link"
POLL_INTERVAL=5

echo "=== Step 5: Monitor Failover Progress ==="
echo "Polling every ${POLL_INTERVAL}s. Press Ctrl+C to stop."
echo "Waiting for all topics to reach FAILED_OVER state..."
echo ""

while true; do
  echo "--- $(date -u +"%Y-%m-%dT%H:%M:%SZ") ---"
  docker exec "${CONTAINER}" rpk shadow status "${SHADOW_LINK}" \
    --print-topic \
    --api-urls "${ADMIN}"

  echo ""
  # Check if any topics are still in FAILING_OVER state
  PENDING=$(docker exec "${CONTAINER}" rpk shadow status "${SHADOW_LINK}" \
    --print-topic \
    --api-urls "${ADMIN}" 2>/dev/null | grep -c "FAILING_OVER" || true)

  if [ "${PENDING}" -eq 0 ]; then
    echo "[OK] No topics in FAILING_OVER state. Proceed to Step 6."
    break
  else
    echo "[WAIT] ${PENDING} topic(s) still failing over. Retrying in ${POLL_INTERVAL}s..."
  fi

  sleep "${POLL_INTERVAL}"
done
