# Active-Passive DR Demo — Redpanda Shadow Linking

This repository contains a Docker Compose-based demo of an **Active-Passive Disaster Recovery** pattern using [Redpanda Shadow Linking (SL)](https://docs.redpanda.com/current/manage/disaster-recovery/shadowing/overview/). It walks through the full DR lifecycle: normal setup, failover, failback, and re-setup.

## Overview

| Cluster | Role | Description |
|---|---|---|
| `redpanda-source` | Active | Handles all production traffic (producers + consumers) |
| `redpanda-destination` | Passive (DR) | Continuously receives replicated data; read-only until failover |
| `redpanda-source-new` | Failback Target | New active cluster provisioned after failover; receives data replicated back from the destination cluster before resuming production traffic | 

Shadow Linking replicates topics, topic properties, ACLs, consumer group offsets, and schema data from the source cluster to the destination cluster asynchronously.

---

### Client Containers

| Container | Type | Cluster | Topic | Consumer Group | Description |
|---|---|---|---|---|---|
| `redpanda-source-producer` | Producer | `redpanda-source` | `topic-1` | — | Original producer — active during normal mode |
| `redpanda-source-consumer` | Consumer | `redpanda-source` | `topic-1` | `source_cg_topic-1_v1` | Original consumer — active during normal mode |
| `redpanda-destination-producer` | Producer | `redpanda-destination` | `topic-1` | — | Failover producer — started after failover when destination becomes the active cluster |
| `redpanda-destination-consumer` | Consumer | `redpanda-destination` | `topic-1` | `source_cg_topic-1_v1` | Failover consumer — started after failover when destination becomes the active cluster |
| `redpanda-source-new-producer` | Producer | `redpanda-source-new` | `topic-1` | — | Failback producer — started after failback when the new source cluster resumes production traffic |
| `redpanda-source-new-consumer` | Consumer | `redpanda-source-new` | `topic-1` | `source_cg_topic-1_v1` | Failback consumer — started after failback when the new source cluster resumes production traffic |

## Project Structure

```
rpanda-sl-demo/
├── compose/
│   └── docker-compose.yaml          # Full cluster topology (source, destination, source-new)
├── cfg/
│   ├── shadow_normal.yml            # Shadow link config: source → destination (normal mode)
│   ├── shadow_normal-new.yml        # Shadow link config: source → destination (re-setup)
│   └── shadow_failback.yml          # Shadow link config: destination → source-new (failback)
├── scripts/
│   ├── start_normal.sh              # Start source + destination clusters
│   ├── start-source-new.sh          # Start the new source cluster (failback)
│   ├── kill-source.sh               # Simulate source cluster outage
│   ├── teardown.sh                  # Stop all clusters and remove volumes
│   ├── logs_normal.sh               # Stream logs for normal-mode services
│   ├── setup/                       # Phase 1: initial DR setup scripts
│   ├── failover/                    # Phase 2: failover scripts
│   ├── failback/                    # Phase 3: failback scripts
│   ├── re-setup/                    # Phase 4: re-setup shadow link scripts
│   └── logs/                        # Timestamped failover state snapshots
├── active-passive-sl.md             # Architecture and DR operations reference
└── README.md
```

---

## Prerequisites

- Docker and Docker Compose installed
- `rpk` available inside the broker containers (bundled)
- All scripts assume you run them from the repository root

---

## Phase 1 — Setup (Normal Mode)

Sets up the source cluster, creates topics, enables Shadow Linking on the destination cluster, creates the shadow link, and starts producers and consumers.

### Step 0 — Start the clusters

Before running any setup scripts, start the source and destination clusters using Docker Compose.

```bash
./scripts/start_normal.sh
```

This starts the following services:
- `redpanda-source-0`, `redpanda-source-1`, `redpanda-source-2`
- `redpanda-destination-0`, `redpanda-destination-1`, `redpanda-destination-2`
- `console-destination` (Redpanda Console for the destination cluster)

Available endpoints after startup:

| Service | Internal | External |
|---|---|---|
| Source Kafka | — | `localhost:19092` |
| Source Schema Registry | — | `http://localhost:18081` |
| Source Pandaproxy | — | `http://localhost:18082` |
| Source Admin API | — | `http://localhost:19644` |
| Destination Kafka | — | `localhost:29092` |
| Destination Schema Registry | — | `http://localhost:28081` |
| Destination Pandaproxy | — | `http://localhost:28082` |
| Destination Admin API | — | `http://localhost:29644` |
| Console (destination) | — | `http://localhost:18080` |

---

### Step 0.1 — (Optional) Tail cluster logs

Stream logs for all source and destination cluster containers to monitor startup and broker activity.

```bash
./scripts/logs_normal.sh
```

Press `Ctrl+C` to stop tailing. This is useful to verify all brokers are healthy before proceeding.

---

### Step 1 — Get source cluster info

Verify the source cluster is running and healthy.

```bash
./scripts/setup/setup-1-get-src-cluster-info.sh
```

Runs `rpk cluster info` against `redpanda-source-0:9092`.

---

### Step 2 — Create topics on the source cluster

Creates `topic-1` through `topic-10` on the source cluster, each with 3 replicas and 3 partitions.

```bash
./scripts/setup/setup-2-create-topics.sh
```

---

### Step 3 — Check Shadow Linking status on destination cluster

Verify whether Shadow Linking is already enabled on the destination cluster.

```bash
./scripts/setup/setup-3-get-dest-sl-enabled.sh
```

Reads the `enable_shadow_linking` cluster config on `redpanda-destination-0`.

---

### Step 4 — Enable Shadow Linking on destination cluster

Enable Shadow Linking on the destination cluster before creating any shadow links.

```bash
./scripts/setup/setup-4-set-dest-sl-enabled.sh
```

Sets `enable_shadow_linking=true` on `redpanda-destination-0`.

---

### Step 5 — Create shadow link (Normal mode)

Copy the shadow link configuration to the destination container and create the link.

```bash
./scripts/setup/setup-5-create-sl-normal.sh
```

Uses `cfg/shadow_normal.yml`. The shadow link is named `dr-normal-shadow-link` and replicates all topics, ACLs, and consumer group offsets from the source to the destination cluster.

---

### Step 6 — Check shadow link status

List all shadow links and display the status of `dr-normal-shadow-link`.

```bash
./scripts/setup/setup-6-get-sl-status.sh
```

---

### Step 7 — Start consumer (source cluster)

Start the consumer service that reads from the source cluster and stream its logs.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.

```bash
./scripts/setup/setup-7-start-consumer-normal.sh
```

Starts the `redpanda-source-consumer` Docker Compose service.

---

### Step 8 — Start producer (source cluster)

Start the producer service that writes to the source cluster and stream its logs.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.


```bash
./scripts/setup/setup-8-start-producer-normal.sh
```

Starts the `redpanda-source-producer` Docker Compose service.

---

### Step 8.1 — (Optional) Verify topics and data in Redpanda Console

Open the Redpanda Console in your browser to inspect topics and confirm messages are being produced.

**URL:** [http://localhost:18080/topics](http://localhost:18080/topics)

The console is connected to the destination cluster. Verify that shadow topics appear and are receiving replicated data from the source.

---

### Step 9 — Inspect consumer group on source cluster

Describe the consumer group `source_cg_topic-1_v1` on the source cluster.

```bash
./scripts/setup/setup-9-get-consumer_group_normal_src.sh
```

---

### Step 10 — Inspect consumer group on destination cluster

Describe the same consumer group on the destination cluster to verify offset replication.

```bash
./scripts/setup/setup-10-get-consumer_group_normal_dest.sh
```

---

### Step 11 — Monitor replication lag

Display the current replication lag for `dr-normal-shadow-link`.

```bash
./scripts/setup/setup-11-get-sl-lag.sh
```

Filters the shadow link status output to show only the `LAG` column. Monitor this continuously to ensure the destination cluster stays in sync.

---

## Phase 2 — Failover

Execute when the **source (active) cluster is unavailable** or you need to switch production traffic to the destination cluster. Follow the steps in order.

> **Warning:** Steps 4 and 8 are irreversible. Complete the earlier steps and validate before proceeding.

### Step 0 — Simulate source cluster failure

To simulate a data center outage, kill all three source cluster containers.

```bash
./scripts/kill-source.sh
```

This forcefully stops `redpanda-source-0`, `redpanda-source-1`, and `redpanda-source-2`. Once killed, producers and consumers connected to the source cluster will begin failing — proceed with the steps below to recover operations on the destination cluster.

---

### Step 1 — Assess the situation

Check whether the source cluster is reachable. If unreachable, verify the destination cluster is healthy.

```bash
./scripts/failover/failover-1-assess-situation.sh
```

- If the source cluster responds: investigate before proceeding — failover may not be needed.
- If the source cluster is unreachable and the destination is healthy: proceed to Step 2.

---

### Step 2 — Verify shadow cluster status

List all shadow links and describe `dr-normal-shadow-link` in detail, including per-topic replication state.

```bash
./scripts/failover/failover-2-verify-shadow-status.sh
```

Before proceeding, confirm:
- Shadow link state is `ACTIVE`
- All topics are in `ACTIVE` state (not `FAULTED`)
- Replication lag is within an acceptable range

---

### Step 3 — Document current state

Capture a timestamped snapshot of the shadow link status to `scripts/logs/` for post-mortem analysis.

```bash
./scripts/failover/failover-3-document-current-state.sh
```

Review the `Lag` column in the output to estimate potential data loss before initiating failover.

---

### Step 4 — Initiate failover

Promote all shadow topics on the destination cluster to writable status.

```bash
./scripts/failover/failover-4-initiate-failover.sh
```

You will be prompted to type `failover` to confirm. This action is **irreversible**.

---

### Step 5 — Monitor failover progress

Poll the shadow link status every 5 seconds until all topics reach `FAILED_OVER` state.

```bash
./scripts/failover/failover-5-monitor-progress.sh
```

Press `Ctrl+C` to stop polling once all topics are confirmed `FAILED_OVER`.

---

### Step 6 — Update application configuration

Print the destination cluster endpoints and verify the cluster accepts connections.

```bash
./scripts/failover/failover-6-update-app-config.sh
```

Update your application configuration to point to the destination cluster:

| Endpoint | Internal | External |
|---|---|---|
| Kafka Brokers | `redpanda-destination-0:9092` (+ `-1`, `-2`) | `host.docker.internal:29092` |
| Schema Registry | `http://redpanda-destination-0:8081` | `http://localhost:28081` |
| Admin API | `http://redpanda-destination-0:9644` | `http://localhost:29644` |
| Pandaproxy | `http://redpanda-destination-0:8082` | `http://localhost:28082` |

---

### Step 6.1 — Start consumer on destination cluster

Start the consumer service pointing to the destination (now active) cluster.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.


```bash
./scripts/failover/failover-6.1-start-consumer-destination.sh
```

---

### Step 6.2 — Start producer on destination cluster

Start the producer service pointing to the destination (now active) cluster.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.


```bash
./scripts/failover/failover-6.2-start-producer-destination.sh
```

---

### Step 7 — Verify application functionality

Confirm producers and consumers are working correctly against the destination cluster. The verification commands in this script are provided as reference — uncomment and adjust as needed.

```bash
./scripts/failover/failover-7-verify-functionality.sh
```

---

### Step 8 — Clean up and stabilize

Once all applications are confirmed operational on the destination cluster, delete the shadow link.

```bash
./scripts/failover/failover-8-cleanup-stabilize.sh
```

You will be prompted to type `delete` to confirm. This action is **irreversible**.

After completing this step, document:
1. Time of failover initiation and completion
2. Estimated data loss based on replication lag captured in Step 3
3. Affected applications and their recovery times
4. Root cause of the source cluster failure
5. Plan for creating a new shadow link (destination → new source) for future DR

---

## Phase 3 — Failback

After the original source cluster is restored (or a new active cluster is provisioned), failback reverses the replication direction so the new active cluster catches up with any data written to the destination during the failover window, then resumes normal operations.

> **Prerequisites:** The new active cluster (`redpanda-source-new`) must be empty (no topics, no schemas) and have the same capacity as the original source cluster.

### Step 0 — Provision the new source cluster

Start the new active cluster containers before running any failback steps.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.

```bash
./scripts/start-source-new.sh
```

This starts `redpanda-source-new-0`, `redpanda-source-new-1`, and `redpanda-source-new-2` and streams their logs until the cluster is ready. Wait until all three brokers appear healthy in the log output before proceeding.

---

### Step 1 — Get new source cluster info

Verify the newly provisioned active cluster is running and healthy.

```bash
./scripts/failback/fb-1-get-src-cluster-info.sh
```

Runs `rpk cluster info` against `redpanda-source-new-0:9092`.

---

### Step 2 — Check Shadow Linking status on new source cluster

Verify whether Shadow Linking is already enabled on the new source cluster.

```bash
./scripts/failback/fb-2-get-src-sl-enabled.sh
```

---

### Step 3 — Enable Shadow Linking on new source cluster

Enable Shadow Linking on the new active cluster (it will act as the shadow/destination during the failback replication phase).

```bash
./scripts/failback/fb-3-set-src-sl-enabled.sh
```

---

### Step 4 — Create shadow link (Failback mode)

Create a new shadow link on the new active cluster, replicating from the destination (current active) cluster back to the new source cluster.

```bash
./scripts/failback/fb-4-create-sl-failback.sh
```

Uses `cfg/shadow_failback.yml`. The shadow link is named `dr-failback-shadow-link`.

- **Source cluster**: `redpanda-destination` (current active after failover)
- **Destination cluster**: `redpanda-source-new` (new active cluster being restored)

---

### Step 5 — Check shadow link status

Verify the failback shadow link is active and replicating.

```bash
./scripts/failback/fb-5-get-sl-status.sh
```

Monitor lag until it approaches zero before proceeding to stop producers and consumers.

---

### Step 6 — Stop producer on destination cluster

Once replication lag is low, stop writes to the destination cluster to freeze its state before initiating failback.

```bash
./scripts/failback/fb-6-stop-producer-destination.sh
```

---

### Step 7 — Stop consumer on destination cluster

Stop the consumer on the destination cluster.

```bash
./scripts/failback/fb-7-stop-consumer-destination.sh
```

---

### Step 7.5 — Wait for full replication to the new source cluster

Before initiating failback, confirm that all data from the destination cluster has been fully replicated to the new source cluster. Use the shadow link status to monitor lag:

```bash
./scripts/failback/fb-5-get-sl-status.sh
```

Wait until the replication lag reaches **0** for all topics. Only proceed to Step 8 once lag is confirmed to be zero — initiating failback while lag is non-zero will result in data loss on the new source cluster.

---

### Step 8 — Initiate failback

Promote all shadow topics on the new source cluster to writable status.

```bash
./scripts/failback/fb-8-initiate-failback.sh
```

You will be prompted to type `failback` to confirm. This action is **irreversible**.

---

### Step 9 — Monitor failback progress

Poll the failback shadow link status every 5 seconds until all topics reach `FAILED_OVER` state.

```bash
./scripts/failback/fb-9-monitor-progress.sh
```

---

### Step 10 — Start consumer on new source cluster

Start the consumer service pointing to the new active cluster.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.

```bash
./scripts/failback/fb-10-start-consumer-source-new.sh
```

---

### Step 11 — Start producer on new source cluster

Start the producer service pointing to the new active cluster.

> **Note:** Open a new terminal window to run this script. It streams consumer logs continuously and will occupy the terminal until stopped with `Ctrl+C`.

```bash
./scripts/failback/fb-11-start-producer-source-new.sh
```

---

### Step 12 — Clean up and stabilize

Once applications are confirmed operational on the new source cluster, delete the failback shadow link.

```bash
./scripts/failback/fb-12-cleanup-stabilize.sh
```

You will be prompted to type `delete` to confirm. After cleanup, set up a new normal-mode shadow link (new source → destination) to re-establish DR protection.

---

## Phase 4 — Re-Setup

Use this after a failover event to restore the DR shadow link from the (now-recovered or new) source cluster to the destination cluster, returning the system to normal mode.

> **Prerequisites:** The destination cluster must be cleaned up (empty) before a new shadow link can be created.

### Step 1 — Clean up destination cluster

Delete all topics on the destination cluster to prepare it for a fresh shadow link.

```bash
./scripts/re-setup/resetup-1-cleanup-destination.sh
```

Deletes all topics on `redpanda-destination`. Verify no data you need is still present before running this step.

---

### Step 2 — Create shadow link (Normal mode, new config)

Create a new shadow link on the destination cluster using the updated normal-mode configuration.

```bash
./scripts/re-setup/resetup-2-create-sl-normal.sh
```

Uses `cfg/shadow_normal-new.yml`. The shadow link is named `dr-normal-shadow-link` and replicates from the current active source cluster to the destination.

---

### Step 3 — Check shadow link status

Verify the new shadow link is active and replication is running.

```bash
./scripts/re-setup/resetup-3-get-sl-status.sh
```

After this step the system is back in normal mode with the destination cluster acting as the passive DR replica.

---

## Teardown

To stop all clusters and remove all container resources and volumes, run:

```bash
./scripts/teardown.sh
```

This runs `docker compose down --volumes --remove-orphans` and removes all named volumes for the source, destination, and new-source clusters. All data will be permanently deleted.

---

## Further Reading

- [Shadow Linking Overview](https://docs.redpanda.com/current/manage/disaster-recovery/shadowing/overview/)
- [Shadow Linking Setup](https://docs.redpanda.com/redpanda-cloud/manage/disaster-recovery/shadowing/setup/)
- [Failover Runbook](https://docs.redpanda.com/redpanda-cloud/manage/disaster-recovery/shadowing/failover-runbook/)
- [Monitoring Shadow Linking](https://docs.redpanda.com/redpanda-cloud/manage/disaster-recovery/shadowing/monitor/)
