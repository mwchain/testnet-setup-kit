#!/usr/bin/env bash
# Shows if your node runs and is synced. Needs only Docker (it asks the containers).
cd "$(dirname "$0")" || exit 1
rpc() { docker compose exec -T "$1" curl -s -m 5 -X POST -H 'content-type: application/json' \
  --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$3\",\"params\":[]}" "http://127.0.0.1:$2"; }
docker compose ps --format 'table {{.Service}}\t{{.State}}\t{{.Status}}'
echo
S=$(rpc mc-node 8547 optimism_syncStatus | docker compose exec -T mc-node jq -c .result 2>/dev/null)
if [ -z "$S" ] || [ "$S" = null ]; then echo "The node does not answer yet (it can take a few minutes after start)."; exit 0; fi
echo "$S" | docker compose exec -T mc-node jq '{latest_block: .unsafe_l2.number, confirmed_on_ethereum: .safe_l2.number, ethereum_blocks_behind: (.head_l1.number - .current_l1.number)}'
GAP=$(echo "$S" | docker compose exec -T mc-node jq '.head_l1.number - .current_l1.number')
[ "${GAP:-99}" -lt 10 ] && echo "OK: in sync with Ethereum" || echo "WAIT: still syncing ($GAP Ethereum blocks behind). The first sync takes a while."
