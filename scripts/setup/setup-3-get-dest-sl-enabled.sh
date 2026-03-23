#!/bin/bash

# Show source cluster info and enable shadow linking.
# Executes rpk inside the redpanda-source-0 container.

CONTAINER="redpanda-destination-0"
BROKERS="redpanda-destination-0:9092"

echo "=== SL is enabled: ==="
docker exec "${CONTAINER}" rpk cluster config get enable_shadow_linking -X brokers="${BROKERS}"

