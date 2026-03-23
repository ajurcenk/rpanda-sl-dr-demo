#!/bin/bash

# Step 7 - Verify Application Functionality
# Tests produce and consume on the destination (failover) cluster
# to confirm applications can use it after failover.

# CONTAINER="redpanda-destination-0"
# BROKERS="redpanda-destination-0:9092,redpanda-destination-1:9092,redpanda-destination-2:9092"
# TOPIC="topic-1"
# GROUP="source_cg_topic-1_v1"
# TEST_KEY="failover-test-key"
# TEST_VALUE="{\"event\": \"failover-verification\", \"timestamp\": \"$(date -u +"%Y-%m-%dT%H:%M:%SZ")\"}"

# echo "=== Step 7: Verify Application Functionality ==="
# echo ""

# echo "--- Producing a test message to '${TOPIC}' on destination cluster ---"
# echo "${TEST_VALUE}" | docker exec -i "${CONTAINER}" rpk topic produce "${TOPIC}" \
#   --brokers "${BROKERS}" \
#   --key "${TEST_KEY}"

# echo ""
# echo "--- Consuming 1 message from '${TOPIC}' using group '${GROUP}' ---"
# docker exec "${CONTAINER}" rpk topic consume "${TOPIC}" \
#   --brokers "${BROKERS}" \
#   --group "${GROUP}" \
#   --num 1

# echo ""
# echo "--- Describing consumer group '${GROUP}' ---"
# docker exec "${CONTAINER}" rpk group describe "${GROUP}" \
#   --brokers "${BROKERS}"

# echo ""
# echo "If produce and consume succeeded, proceed to Step 8."
