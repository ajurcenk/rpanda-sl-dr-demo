#!/bin/bash

# Delete all topics and consumer groups on the destination cluster.

CONTAINER="redpanda-destination-0"
BROKERS="redpanda-destination-0:9092,redpanda-destination-1:9092,redpanda-destination-2:9092"
ADMIN="redpanda-destination-0:9644"

echo "=== Deleting all topics on destination cluster ==="
TOPICS=$(docker exec "${CONTAINER}" rpk topic list --brokers "${BROKERS}" 2>/dev/null | awk '{print $1}')

if [ -z "${TOPICS}" ]; then
  echo "No topics found."
else
  for TOPIC in ${TOPICS}; do
    echo "Deleting topic: ${TOPIC}"
    docker exec "${CONTAINER}" rpk topic delete "${TOPIC}" --brokers "${BROKERS}"
  done
fi

# echo ""
# echo "=== Deleting all consumer groups on destination cluster ==="
# GROUPS=$(docker exec "${CONTAINER}" rpk group list --brokers "${BROKERS}" 2>/dev/null | awk '{print $1}')

# if [ -z "${GROUPS}" ]; then
#   echo "No consumer groups found."
# else
#   for GROUP in ${GROUPS}; do
#     echo "Deleting consumer group: ${GROUP}"
#     docker exec "${CONTAINER}" rpk group delete "${GROUP}" --brokers "${BROKERS}"
#   done
# fi

# echo ""
# echo "=== Verifying topics ==="
# docker exec "${CONTAINER}" rpk topic list --brokers "${BROKERS}"

# echo ""
# echo "=== Verifying consumer groups ==="
# docker exec "${CONTAINER}" rpk group list --brokers "${BROKERS}"
