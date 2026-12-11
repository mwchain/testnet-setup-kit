#!/usr/bin/env bash
# Shows if your validator runs and is synced. Needs only Docker (it asks the containers).
cd "$(dirname "$0")" || exit 1
docker compose ps --format 'table {{.Service}}\t{{.State}}\t{{.Status}}'
echo
# The Ethereum block mc-node has read up to, from its recent log (empty if it has not logged one yet).
L1_READ=$(docker compose logs --no-log-prefix --tail 300 mc-node 2>/dev/null | grep -oE 'origin=0x[0-9a-f]{64}:[0-9]+' | tail -1 | cut -d: -f2)
docker compose exec -T -e L1_READ="$L1_READ" mc-reth bash -s < ../image/sync-status.sh
echo
for s in mc-proposer mc-challenger; do echo "-- $s"; docker compose logs --tail 3 "$s" 2>/dev/null | cut -c1-200; done
