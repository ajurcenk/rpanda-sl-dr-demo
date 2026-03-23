#!/bin/bash


CONTAINER="redpanda-source-new-0"
BROKERS="redpanda-source-new-0:9092"

echo "=== SL is enabled: ==="
docker exec "${CONTAINER}" rpk cluster config get enable_shadow_linking -X brokers="${BROKERS}"

