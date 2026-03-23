#!/bin/bash

# Stream logs for all containers started by start_normal.sh:
# source cluster, destination cluster, and console-destination.

COMPOSE_FILE="$(dirname "$0")/../compose/docker-compose.yaml"

docker compose -f "${COMPOSE_FILE}" logs -f \
  redpanda-source-0 \
  redpanda-source-1 \
  redpanda-source-2 \
  redpanda-destination-0 \
  redpanda-destination-1 \
  redpanda-destination-2 \
  console-destination
