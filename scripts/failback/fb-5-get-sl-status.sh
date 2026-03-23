#!/bin/bash

# Check the SL status
# Copies the config file into the container and runs rpk shadow create.

CONTAINER="redpanda-source-new-0"
ADMIN="redpanda-source-new-0:9644"

echo ""
echo "=== Listing shadow links ==="
docker exec "${CONTAINER}" rpk shadow list \
  --api-urls "${ADMIN}"

echo "=== Listing shadow links ==="
docker exec "${CONTAINER}" rpk shadow status dr-failback-shadow-link \
  --api-urls "${ADMIN}"
