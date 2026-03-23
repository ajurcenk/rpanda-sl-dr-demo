#!/bin/bash

# Enable shadow linking.
# Executes rpk inside the redpanda-destination-0 container.

CONTAINER="redpanda-destination-0"
BROKERS="redpanda-destination-0:9092"

echo "=== SL is enabled: ==="
docker exec "${CONTAINER}" rpk cluster config set enable_shadow_linking true -X brokers="${BROKERS}"

