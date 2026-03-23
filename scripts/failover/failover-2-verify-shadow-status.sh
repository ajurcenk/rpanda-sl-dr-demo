#!/bin/bash

# Step 2 - Verify Shadow Cluster Status
# Lists all shadow links and checks the state of the shadow link
# and its topics on the destination (failover) cluster.

CONTAINER="redpanda-destination-0"
ADMIN="redpanda-destination-0:9644"
SHADOW_LINK="dr-normal-shadow-link"

echo "=== Step 2: Verify Shadow Cluster Status ==="
echo ""

echo "--- Listing all shadow links ---"
docker exec "${CONTAINER}" rpk shadow list \
  --api-urls "${ADMIN}"

echo ""
echo "--- Describing shadow link '${SHADOW_LINK}' ---"
docker exec "${CONTAINER}" rpk shadow describe "${SHADOW_LINK}" \
  --api-urls "${ADMIN}"

echo ""
echo "--- Shadow link status (with topic detail) ---"
docker exec "${CONTAINER}" rpk shadow status "${SHADOW_LINK}" \
  --print-topic \
  --api-urls "${ADMIN}"

echo ""
echo "Verify before proceeding:"
echo "  - Shadow link state is ACTIVE"
echo "  - Topics are in ACTIVE state (not FAULTED)"
echo "  - Replication lag is within acceptable range"
