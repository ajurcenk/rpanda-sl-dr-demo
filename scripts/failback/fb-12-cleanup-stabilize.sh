#!/bin/bash

# Step 12 - Clean Up and Stabilize
# Deletes the shadow link once all applications are running normally
# on the destination (failover) cluster.
#

CONTAINER="redpanda-source-new-0"
ADMIN="redpanda-source-new-0:9644"
SHADOW_LINK="dr-failback-shadow-link"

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