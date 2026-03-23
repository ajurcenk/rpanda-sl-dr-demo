#!/bin/bash

# Step 1 - Create topics topic-1 through topic-10 on the source cluster.
# Executes rpk inside the redpanda-source-0 container.

CONTAINER="redpanda-source-0"
BROKERS="redpanda-source-0:9092"

echo "=== Creating topics on source cluster ==="
for i in {1..10}; do
  docker exec "${CONTAINER}" rpk topic create "topic-$i" \
    -r 3 \
    -p 3 \
    --brokers "${BROKERS}"
done

echo ""
echo "=== Listing created topics ==="
docker exec "${CONTAINER}" rpk topic list --brokers "${BROKERS}"
