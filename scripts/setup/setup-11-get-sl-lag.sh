#!/bin/bash

# Create shadow link on the destination cluster using shadow_normal.yml config.
# Copies the config file into the container and runs rpk shadow create.

CONTAINER="redpanda-destination-0"
CONFIG_FILE="$(dirname "$0")/../shadow_normal.yml"
REMOTE_CONFIG="/tmp/shadow_normal.yml"
ADMIN="redpanda-destination-0:9644"

echo ""
echo "=== Listing shadow links ==="
docker exec "${CONTAINER}" rpk shadow status dr-normal-shadow-link \
  --api-urls "${ADMIN}" | grep -E "LAG|Lag"
