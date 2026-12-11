#!/usr/bin/env bash
# Shows if your validator runs and is synced. Needs only Docker (it asks the containers).
cd "$(dirname "$0")" || exit 1
docker compose ps --format 'table {{.Service}}\t{{.State}}\t{{.Status}}'
echo
S=$(docker compose exec -T mc-node curl -s -m 5 -X POST -H 'content-type: application/json' \
  --data '{"jsonrpc":"2.0","id":1,"method":"optimism_syncStatus","params":[]}' http://127.0.0.1:8547 \
  | docker compose exec -T mc-node jq -c .result 2>/dev/null)
if [ -z "$S" ] || [ "$S" = null ]; then echo "The node does not answer yet (it can take a few minutes after start)."; exit 0; fi
echo "$S" | docker compose exec -T mc-node jq '{latest_block: .unsafe_l2.number, confirmed_on_ethereum: .safe_l2.number, ethereum_blocks_behind: (.head_l1.number - .current_l1.number)}'
GAP=$(echo "$S" | docker compose exec -T mc-node jq '.head_l1.number - .current_l1.number')
[ "${GAP:-99}" -lt 10 ] && echo "OK: in sync with Ethereum" || echo "WAIT: still syncing ($GAP Ethereum blocks behind)"
echo
for s in mc-proposer mc-challenger; do echo "-- $s"; docker compose logs --tail 3 "$s" 2>/dev/null | cut -c1-200; done
