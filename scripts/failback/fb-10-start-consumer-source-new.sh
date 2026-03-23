#!/bin/bash

# Start the redpanda-source-new-consumer service and stream its logs.

COMPOSE_FILE="$(dirname "$0")/../../compose/docker-compose.yaml"

echo "=== Starting redpanda-source-new-consumer ==="
docker compose -f "${COMPOSE_FILE}" up -d redpanda-source-new-consumer

echo ""
echo "=== Streaming consumer logs (Ctrl+C to stop) ==="
docker compose -f "${COMPOSE_FILE}" logs -f redpanda-source-new-consumer
