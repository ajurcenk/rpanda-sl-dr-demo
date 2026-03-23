#!/bin/bash

# Step 3 - Document Current State
# Captures the current shadow link status and replication lag
# to a timestamped log file for post-mortem analysis.

CONTAINER="redpanda-destination-0"
ADMIN="redpanda-destination-0:9644"
SHADOW_LINK="dr-normal-shadow-link"

LOG_DIR="$(dirname "$0")/../logs"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/failover-status-$(date +%Y%m%d-%H%M%S).log"

echo "=== Step 3: Document Current State ==="
echo ""
echo "Capturing shadow link status to: ${LOG_FILE}"
echo ""

docker exec "${CONTAINER}" rpk shadow status "${SHADOW_LINK}" \
  --print-topic \
  --api-urls "${ADMIN}" | tee "${LOG_FILE}"

echo ""
echo "State captured to: ${LOG_FILE}"
echo "Review the Lag column to estimate potential data loss before proceeding to Step 4."
