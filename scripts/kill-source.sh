#!/bin/bash

# Kill the source cluster containers (redpanda-source-0, 1, 2).

echo "=== Killing source cluster containers ==="
docker kill redpanda-source-0 redpanda-source-1 redpanda-source-2

echo ""
echo "=== Container status ==="
docker ps -a --filter "name=redpanda-source-0" \
             --filter "name=redpanda-source-1" \
             --filter "name=redpanda-source-2" \
             --format "table {{.Names}}\t{{.Status}}"
