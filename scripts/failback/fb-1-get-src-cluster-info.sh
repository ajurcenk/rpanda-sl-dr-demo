#!/bin/bash

# Show source cluster info and enable shadow linking.
# Executes rpk inside the redpanda-source-0 container.

CONTAINER="redpanda-source-new-0"
BROKERS="redpanda-source-new-0:9092"
ADMIN="redpanda-source-new-0:9644"

echo "=== Cluster Info ==="
docker exec "${CONTAINER}" rpk cluster info -X brokers="${BROKERS}"

