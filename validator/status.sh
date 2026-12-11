#!/usr/bin/env bash
# Shows if your validator runs and is synced. Needs only Docker (it asks the containers).
cd "$(dirname "$0")" || exit 1
docker compose ps --format 'table {{.Service}}\t{{.State}}\t{{.Status}}'
echo
S=$(docker compose exec -T mc-node curl -s -m 5 -X POST -H 'content-type: application/json' \
  --data '{"jsonrpc":"2.0","id":1,"method":"optimism_syncStatus","params":[]}' http://127.0.0.1:8547 \
  | docker compose exec -T mc-node jq -c .result 2>/dev/null)
if [ -z "$S" ] || [ "$S" = null ]; then echo "The node does not answer yet (it can take a few minutes after start)."; exit 0; fi
echo "$S" | docker compose exec -T mc-node jq '{latest_block: .unsafe_l2.number, confirmed_on_ethereum: .safe_l2.number, ethereum_blocks_behind: (if .head_l1.number > 0 then (.head_l1.number - .current_l1.number) else null end)}'
# GAP = how many Ethereum blocks the node still has to read (empty until it has seen Ethereum).
GAP=$(echo "$S" | docker compose exec -T mc-node jq 'if .head_l1.number > 0 then .head_l1.number - .current_l1.number else empty end')
LATEST=$(echo "$S" | docker compose exec -T mc-node jq '.unsafe_l2.number')
if [ -z "$GAP" ]; then echo "WAIT: starting up, the node has not seen Ethereum yet"
elif [ "$GAP" -ge 10 ]; then echo "WAIT: still syncing ($GAP Ethereum blocks behind). The first sync takes a while."
elif [ "${LATEST:-0}" -gt 0 ]; then echo "OK: in sync with Ethereum"
else echo "WAIT: almost there, the node is still loading the chain"; fi
echo
for s in mc-proposer mc-challenger; do echo "-- $s"; docker compose logs --tail 3 "$s" 2>/dev/null | cut -c1-200; done
