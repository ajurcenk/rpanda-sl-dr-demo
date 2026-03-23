#!/bin/bash

# Step 4 - Initiate Failover
# Fails over all topics in the shadow link on the destination cluster.
# This promotes all shadow topics to writable status.
#
# WARNING: This action is irreversible. Ensure Step 1-3 are completed
#          and failover is truly necessary before running this script.

CONTAINER="redpanda-destination-0"
ADMIN="redpanda-destination-0:9644"
SHADOW_LINK="dr-normal-shadow-link"

echo "=== Step 4: Initiate Failover ==="
echo ""
echo "WARNING: This will fail over ALL topics in shadow link '${SHADOW_LINK}'."
echo "         This action is IRREVERSIBLE."
echo ""
read -r -p "Type 'failover' to confirm: " CONFIRM

if [ "${CONFIRM}" != "failover" ]; then
  echo "Aborted."
  exit 1
fi

echo ""
echo "--- Initiating failover for all topics in '${SHADOW_LINK}' ---"
docker exec "${CONTAINER}" rpk shadow failover --no-confirm "${SHADOW_LINK}" \
  --all \
  --api-urls "${ADMIN}"

echo ""
echo "Failover initiated. Proceed to Step 5 to monitor progress."
