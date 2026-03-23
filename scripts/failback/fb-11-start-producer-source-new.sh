#!/bin/bash

# Start the redpanda-source-new-producer service and stream its logs.

COMPOSE_FILE="$(dirname "$0")/../../compose/docker-compose.yaml"

echo "=== Starting redpanda-source-new-producer ==="
docker compose -f "${COMPOSE_FILE}" up -d redpanda-source-new-producer

echo ""
echo "=== Streaming producer logs (Ctrl+C to stop) ==="
docker compose -f "${COMPOSE_FILE}" logs -f redpanda-source-new-producer
