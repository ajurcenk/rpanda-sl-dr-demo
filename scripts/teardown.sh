#!/bin/bash

# Stop docker-compose and remove all volumes (storage).

COMPOSE_FILE="$(dirname "$0")/../compose/docker-compose.yaml"

echo "=== Stopping containers ==="
docker compose -f "${COMPOSE_FILE}" down --volumes --remove-orphans

echo ""
echo "=== Removing named volumes ==="
docker volume rm \
  redpanda-sr_redpanda-source-0 \
  redpanda-sr_redpanda-source-1 \
  redpanda-sr_redpanda-source-2 \
  redpanda-sr_redpanda-destination-0 \
  redpanda-sr_redpanda-destination-1 \
  redpanda-sr_redpanda-destination-2 \
  redpanda-sr_redpanda-source-new-0 \
  redpanda-sr_redpanda-source-new-1 \
  redpanda-sr_redpanda-source-new-2 \
  2>/dev/null || true

echo ""
echo "=== Done. All containers stopped and storage deleted. ==="
