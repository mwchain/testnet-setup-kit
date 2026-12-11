#!/usr/bin/env bash
# Says if this node is in sync. status.sh runs it inside the mc-reth container.
# It compares your node (port 8545) with the public network RPC, using standard Ethereum calls only.
#   latest block    = the newest block your node has
#   confirmed block = the newest block your node has checked against Ethereum ("safe")
#   ethereum blocks left = how many Ethereum blocks the node still has to read
LOCAL=http://127.0.0.1:8545
NET="${SEQUENCER_RPC_URL:-https://testnet-rpc.mwchain.io}"
MAX_CONFIRMED_GAP=3600   # seconds. The network confirms blocks in batches, so a synced node can trail it a little.

block() { # <rpc url> <latest|safe>  ->  "<number> <timestamp>" in decimal, or nothing
  curl -s -m 5 -X POST -H 'content-type: application/json' \
    --data "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"eth_getBlockByNumber\",\"params\":[\"$2\",false]}" "$1" \
    | jq -r '.result | select(. != null) | "\(.number) \(.timestamp)"' 2>/dev/null \
    | { read -r n t && echo "$((n)) $((t))"; }
}

read -r LATEST _ <<<"$(block "$LOCAL" latest)"
[ -n "$LATEST" ] || { echo "The node does not answer yet (it can take a few minutes after start)."; exit 0; }
read -r SAFE SAFE_T <<<"$(block "$LOCAL" safe)"
read -r NET_LATEST _ <<<"$(block "$NET" latest)"
read -r NET_SAFE NET_SAFE_T <<<"$(block "$NET" safe)"
SAFE=${SAFE:-0} SAFE_T=${SAFE_T:-0}

echo "latest_block:          $LATEST"
echo "confirmed_on_ethereum: $SAFE"
echo "network_block:         ${NET_LATEST:-unknown}"
echo "network_confirmed:     ${NET_SAFE:-unknown}"
# How much of Ethereum the node still has to read. status.sh passes L1_READ (the Ethereum block mc-node
# has reached, from its log); the Ethereum head comes from your own L1_RPC_URL.
L1_LEFT=""
if [ -n "${L1_READ:-}" ] && [ -n "${L1_RPC_URL:-}" ]; then
  L1_HEAD=$(curl -s -m 5 -X POST -H 'content-type: application/json' \
    --data '{"jsonrpc":"2.0","id":1,"method":"eth_blockNumber","params":[]}' "$L1_RPC_URL" | jq -r '.result // empty' 2>/dev/null)
  [ -n "$L1_HEAD" ] && L1_LEFT=$(( L1_HEAD - L1_READ < 0 ? 0 : L1_HEAD - L1_READ ))
fi
echo "ethereum_blocks_left:  ${L1_LEFT:-unknown}"
echo

if [ -z "$NET_LATEST" ] || [ -z "$NET_SAFE" ]; then
  echo "CANNOT CHECK: the network RPC ($NET) does not answer, so your node cannot be compared. Try again later."
  exit 0
fi
BEHIND=$((NET_LATEST - LATEST))
CONFIRMED_GAP=$((NET_SAFE_T - SAFE_T))
if [ "$LATEST" -eq 0 ]; then echo "WAIT: starting up, the node has no blocks yet"
elif [ "$SAFE" -eq 0 ]; then echo "WAIT: starting up, the node has not confirmed any block with Ethereum yet"
elif [ "$BEHIND" -ge 10 ]; then
  echo "WAIT: still syncing ($BEHIND blocks behind the network${L1_LEFT:+, $L1_LEFT Ethereum blocks left to read}). The first sync takes a while."
  [ -n "$L1_LEFT" ] && echo "      The block number jumps each time the node reaches data saved on Ethereum: run ./status.sh again later."
elif [ "$CONFIRMED_GAP" -gt "$MAX_CONFIRMED_GAP" ]; then
  echo "WAIT: still checking blocks against Ethereum (confirmed blocks are $((CONFIRMED_GAP / 60)) minutes behind the network)"
else echo "OK: in sync with Ethereum ($((BEHIND > 0 ? BEHIND : 0)) blocks behind the network)"; fi
