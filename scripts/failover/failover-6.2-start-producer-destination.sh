#!/bin/bash

# Start the redpanda-destination-producer service and stream its logs.

COMPOSE_FILE="$(dirname "$0")/../../compose/docker-compose.yaml"

echo "=== Starting redpanda-destination-producer ==="
docker compose -f "${COMPOSE_FILE}" up -d redpanda-destination-producer

echo ""
echo "=== Streaming producer logs (Ctrl+C to stop) ==="
docker compose -f "${COMPOSE_FILE}" logs -f redpanda-destination-producer
