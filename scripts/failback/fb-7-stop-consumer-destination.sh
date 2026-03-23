#!/bin/bash

# Gracefully stop the redpanda-destination-consumer container.

COMPOSE_FILE="$(dirname "$0")/../../compose/docker-compose.yaml"

echo "=== Stopping redpanda-destination-consumer ==="
docker compose -f "${COMPOSE_FILE}" stop redpanda-destination-consumer

echo ""
echo "=== Container status ==="
docker ps -a --filter "name=redpanda-destination-consumer" \
             --format "table {{.Names}}\t{{.Status}}"
