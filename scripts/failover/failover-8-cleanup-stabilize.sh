#!/bin/bash

# Step 8 - Clean Up and Stabilize
# Deletes the shadow link once all applications are running normally
# on the destination (failover) cluster.
#
# NOTE: Only run this after Step 7 confirms applications are fully operational.

CONTAINER="redpanda-destination-0"
ADMIN="redpanda-destination-0:9644"
SHADOW_LINK="dr-normal-shadow-link"

echo "=== Step 8: Clean Up and Stabilize ==="
echo ""
echo "--- Current shadow link status before cleanup ---"
docker exec "${CONTAINER}" rpk shadow list \
  --api-urls "${ADMIN}"

echo ""
echo "WARNING: Deleting the shadow link '${SHADOW_LINK}' is irreversible."
echo "         Only proceed if all applications are running on the destination cluster."
echo ""
read -r -p "Type 'delete' to confirm deletion of the shadow link: " CONFIRM

if [ "${CONFIRM}" != "delete" ]; then
  echo "Aborted. Shadow link was NOT deleted."
  exit 0
fi

echo ""
echo "--- Deleting shadow link '${SHADOW_LINK}' ---"
docker exec "${CONTAINER}" rpk shadow delete --no-confirm "${SHADOW_LINK}" \
  --api-urls "${ADMIN}"

echo ""
echo "--- Verifying shadow link is removed ---"
docker exec "${CONTAINER}" rpk shadow list \
  --api-urls "${ADMIN}"

echo ""
echo "=== Failover complete ==="
echo ""
echo "Post-failover actions:"
echo "  1. Document: time of failover initiation and completion"
echo "  2. Document: estimated data loss based on replication lag from Step 3"
echo "  3. Document: affected applications and recovery times"
echo "  4. Plan: assess source cluster root cause"
echo "  5. Plan: create a new shadow link with destination as source for future DR"
