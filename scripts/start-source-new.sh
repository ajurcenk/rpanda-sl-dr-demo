#!/bin/bash

# Start the new source cluster containers (redpanda-source-new-0, 1, 2) only.

COMPOSE_FILE="$(dirname "$0")/../compose/docker-compose.yaml"

echo "=== Starting new source cluster ==="
docker compose -f "${COMPOSE_FILE}" up -d \
  redpanda-source-new-0 \
  redpanda-source-new-1 \
  redpanda-source-new-2

echo ""
echo "=== Streaming cluster logs (Ctrl+C to stop) ==="
docker compose -f "${COMPOSE_FILE}" logs -f \
  redpanda-source-new-0 \
  redpanda-source-new-1 \
  redpanda-source-new-2
