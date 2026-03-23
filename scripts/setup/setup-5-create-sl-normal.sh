#!/bin/bash

# Create shadow link on the destination cluster using shadow_normal.yml config.
# Copies the config file into the container and runs rpk shadow create.

CONTAINER="redpanda-destination-0"
CONFIG_FILE="$(dirname "$0")/../../cfg/shadow_normal.yml"
REMOTE_CONFIG="/tmp/shadow_normal.yml"
ADMIN="redpanda-destination-0:9644"

echo "=== Copying shadow link config to '${CONTAINER}' ==="
docker cp "${CONFIG_FILE}" "${CONTAINER}:${REMOTE_CONFIG}"

echo ""
echo "=== Creating shadow link on destination cluster ==="
docker exec "${CONTAINER}" rpk shadow create  --no-confirm  \
  --config-file "${REMOTE_CONFIG}" \
  --api-urls "${ADMIN}"

# echo ""
# echo "=== Listing shadow links ==="
# docker exec "${CONTAINER}" rpk shadow list \
#   --api-urls "${ADMIN}"
