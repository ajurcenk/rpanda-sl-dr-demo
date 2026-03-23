#!/bin/bash

# Step 1 - Assess the Situation
# Checks if the primary (source) cluster is responding.
# If unreachable, checks the failover (destination) cluster health.

SOURCE_CONTAINER="redpanda-destination-0"
SOURCE_BROKERS="redpanda-source-0:9092,redpanda-source-1:9092,redpanda-source-2:9092"

DEST_CONTAINER="redpanda-destination-0"
DEST_BROKERS="redpanda-destination-0:9092,redpanda-destination-1:9092,redpanda-destination-2:9092"

echo "=== Step 1: Assess the Situation ==="
echo ""

echo "--- Checking primary (source) cluster health ---"
if docker exec "${SOURCE_CONTAINER}" rpk cluster info --brokers "${SOURCE_BROKERS}"; then
  echo ""
  echo "[OK] Primary cluster is responding. Failover may NOT be necessary."
  echo "     Investigate further before initiating failover."
else
  echo ""
  echo "[ALERT] Primary cluster is unreachable. Checking failover (destination) cluster..."
  echo ""
  echo "--- Checking failover (destination) cluster health ---"
  if docker exec "${DEST_CONTAINER}" rpk cluster info --brokers "${DEST_BROKERS}"; then
    echo ""
    echo "[OK] Destination cluster is healthy. Proceed to Step 2."
  else
    echo ""
    echo "[ERROR] Destination cluster is also unreachable. Investigate infrastructure."
    exit 1
  fi
fi
