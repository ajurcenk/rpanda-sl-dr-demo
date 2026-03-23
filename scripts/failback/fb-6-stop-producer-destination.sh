#!/bin/bash

# Gracefully stop the redpanda-destination-producer container.

COMPOSE_FILE="$(dirname "$0")/../../compose/docker-compose.yaml"

echo "=== Stopping redpanda-destination-producer ==="
docker compose -f "${COMPOSE_FILE}" stop redpanda-destination-producer

echo ""
echo "=== Container status ==="
docker ps -a --filter "name=redpanda-destination-producer" \
             --format "table {{.Names}}\t{{.Status}}"
