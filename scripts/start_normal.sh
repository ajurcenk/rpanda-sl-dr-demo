#!/bin/bash

# Start the source cluster, destination cluster, and console-destination.
# The new source cluster (redpanda-source-new-*) is excluded.

COMPOSE_FILE="$(dirname "$0")/../compose/docker-compose.yaml"

echo "=== Starting source and destination clusters ==="
docker compose -f "${COMPOSE_FILE}" up -d \
  redpanda-source-0 \
  redpanda-source-1 \
  redpanda-source-2 \
  redpanda-destination-0 \
  redpanda-destination-1 \
  redpanda-destination-2 \
  console-destination

echo ""
echo "=== Container status ==="
docker ps --filter "name=redpanda-source-0" \
          --filter "name=redpanda-source-1" \
          --filter "name=redpanda-source-2" \
          --filter "name=redpanda-destination-0" \
          --filter "name=redpanda-destination-1" \
          --filter "name=redpanda-destination-2" \
          --filter "name=redpanda-console-destination" \
          --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "=== Endpoints ==="
echo "  Source Kafka (external):              localhost:19092"
echo "  Source Schema Registry (external):    http://localhost:18081"
echo "  Source Pandaproxy (external):         http://localhost:18082"
echo "  Source Admin API (external):          http://localhost:19644"
echo ""
echo "  Destination Kafka (external):         localhost:29092"
echo "  Destination Schema Registry (ext):    http://localhost:28081"
echo "  Destination Pandaproxy (external):    http://localhost:28082"
echo "  Destination Admin API (external):     http://localhost:29644"
echo ""
echo "  Console (destination):                http://localhost:18080"
