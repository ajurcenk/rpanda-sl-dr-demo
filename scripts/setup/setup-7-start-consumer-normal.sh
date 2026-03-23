#!/bin/bash

# Start the redpanda-source-consumer service and stream its logs.

COMPOSE_FILE="$(dirname "$0")/../../compose/docker-compose.yaml"

echo "=== Starting redpanda-source-consumer ==="
docker compose -f "${COMPOSE_FILE}" up -d redpanda-source-consumer

echo ""
echo "=== Streaming consumer logs (Ctrl+C to stop) ==="
docker compose -f "${COMPOSE_FILE}" logs -f redpanda-source-consumer
