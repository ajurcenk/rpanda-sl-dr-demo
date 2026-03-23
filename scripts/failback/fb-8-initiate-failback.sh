#!/bin/bash

# Step 8 - Initiate failback for failback
# Fails over all topics in the shadow link on the new cluster.
# This promotes all shadow topics to writable status.
#


CONTAINER="redpanda-source-new-0"
ADMIN="redpanda-source-new-0:9644"
SHADOW_LINK="dr-failback-shadow-link"

echo "=== Step 4: Initiate Failover ==="
echo ""
echo "WARNING: This will fail over ALL topics in shadow link '${SHADOW_LINK}'."
echo "         This action is IRREVERSIBLE."
echo ""
read -r -p "Type 'failback' to confirm: " CONFIRM

if [ "${CONFIRM}" != "failback" ]; then
  echo "Aborted."
  exit 1
fi

echo ""
echo "--- Initiating failover for all topics in '${SHADOW_LINK}' ---"
docker exec "${CONTAINER}" rpk shadow failover --no-confirm "${SHADOW_LINK}" \
  --all \
  --api-urls "${ADMIN}"

echo ""
echo "Failback initiated."
