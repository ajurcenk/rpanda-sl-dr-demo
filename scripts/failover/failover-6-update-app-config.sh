#!/bin/bash

# Step 6 - Update Application Configuration
# Prints the new destination cluster broker addresses to update
# application connection strings after failover.
# Update your application configs to point to these endpoints.

DEST_CONTAINER="redpanda-destination-0"
DEST_BROKERS_INTERNAL="redpanda-destination-0:9092,redpanda-destination-1:9092,redpanda-destination-2:9092"
DEST_BROKER_EXTERNAL="host.docker.internal:29092"
DEST_SCHEMA_REGISTRY_INTERNAL="http://redpanda-destination-0:8081"
DEST_SCHEMA_REGISTRY_EXTERNAL="http://localhost:28081"
DEST_ADMIN_INTERNAL="http://redpanda-destination-0:9644"
DEST_ADMIN_EXTERNAL="http://localhost:29644"
DEST_PANDAPROXY_INTERNAL="http://redpanda-destination-0:8082"
DEST_PANDAPROXY_EXTERNAL="http://localhost:28082"

echo "=== Step 6: Update Application Configuration ==="
echo ""
echo "Redirect your applications to the destination (failover) cluster:"
echo ""
echo "  Kafka Brokers (internal):       ${DEST_BROKERS_INTERNAL}"
echo "  Kafka Broker (external):        ${DEST_BROKER_EXTERNAL}"
echo "  Schema Registry (internal):     ${DEST_SCHEMA_REGISTRY_INTERNAL}"
echo "  Schema Registry (external):     ${DEST_SCHEMA_REGISTRY_EXTERNAL}"
echo "  Admin API (internal):           ${DEST_ADMIN_INTERNAL}"
echo "  Admin API (external):           ${DEST_ADMIN_EXTERNAL}"
echo "  Pandaproxy (internal):          ${DEST_PANDAPROXY_INTERNAL}"
echo "  Pandaproxy (external):          ${DEST_PANDAPROXY_EXTERNAL}"
echo ""
echo "Actions required:"
echo "  1. Update bootstrap_servers / brokers in your application configs"
echo "  2. Update Schema Registry URLs if used"
echo "  3. Restart applications to pick up the new connection settings"
echo "  4. Verify network connectivity from application hosts to destination brokers"
echo ""

echo "--- Verifying destination cluster is accepting connections ---"
docker exec "${DEST_CONTAINER}" rpk cluster info \
  --brokers "${DEST_BROKERS_INTERNAL}"
