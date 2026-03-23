#!/bin/bash

# Consume records from topic-1 on the source cluster.
# Consumer group: source_cg_topic-1_v1
# Executes rpk inside the redpanda-source-0 container.

TOPIC="topic-1"
CONTAINER="redpanda-destination-0"
BROKERS="redpanda-destination-0:9092"
GROUP="source_cg_topic-1_v1"

echo "Consuming from topic '${TOPIC}' with group '${GROUP}'..."
echo "Press Ctrl+C to stop."

docker exec -it "${CONTAINER}" rpk group describe "${GROUP}"  \
  --brokers "${BROKERS}" 
