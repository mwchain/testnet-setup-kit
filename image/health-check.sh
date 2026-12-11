#!/usr/bin/env bash
# Checks that this machine is ready to run a validator. It only reads: it never sends a transaction.
# Staking, leaving and withdrawing are done on the validator platform, not here.
set -uo pipefail

fail=0
ok()  { echo "OK    $*"; }
bad() { echo "FAIL  $*"; fail=1; }
need() { [ -n "${!1:-}" ] || { echo "ERROR: $1 is not set (see validator.env)" >&2; exit 1; }; }
for v in L1_RPC_URL L1_BEACON_URL VALIDATOR_PRIVATE_KEY VALIDATOR_REGISTRY DISPUTE_GAME_FACTORY; do need "$v"; done

case "$L1_RPC_URL$L1_BEACON_URL$VALIDATOR_PRIVATE_KEY" in *YOUR-*) echo "ERROR: validator.env or validator.key.env still has YOUR-... placeholders" >&2; exit 1 ;; esac
ME=$(cast wallet address --private-key "$VALIDATOR_PRIVATE_KEY" 2>/dev/null) || { echo "ERROR: VALIDATOR_PRIVATE_KEY in validator.key.env is not a valid private key" >&2; exit 1; }
RPC="${L2_PUBLIC_RPC_URL:-http://mc-reth:8545}"
echo "Wallet: $ME   (it must be the wallet you staked with on the validator platform)"
echo

# Ethereum (Sepolia)
id=$(cast chain-id --rpc-url "$L1_RPC_URL" 2>/dev/null || true)
[ "$id" = "${L1_CHAIN_ID:-11155111}" ] && ok "Sepolia RPC answers" || bad "L1_RPC_URL does not answer as Sepolia (got '${id:-nothing}')"
curl -s -m 10 -X POST -H 'content-type: application/json' \
  --data '{"jsonrpc":"2.0","id":1,"method":"debug_getRawHeader","params":["latest"]}' "$L1_RPC_URL" | grep -q '"result"' \
  && ok "Sepolia RPC has the debug API" || bad "Your Sepolia RPC has no debug API (debug_getRawHeader). The challenger needs it: use a plan that includes it"
curl -sf -m 10 "$L1_BEACON_URL/eth/v1/node/version" >/dev/null && ok "Beacon URL answers" || bad "L1_BEACON_URL does not answer"

# NILA chain
id=$(cast chain-id --rpc-url "$RPC" 2>/dev/null || true)
[ "$id" = "$L2_CHAIN_ID" ] && ok "NILA chain RPC answers" || bad "NILA chain RPC does not answer (got '${id:-nothing}')"
[ -s /chain/prestate.bin.gz ] && ok "Fault-proof file present" || bad "chain/prestate.bin.gz is missing: download the whole folder"
if [ -n "${P2P_STATIC_PEERS:-}" ]; then
  host=$(echo "$P2P_STATIC_PEERS" | cut -d/ -f3); port=$(echo "$P2P_STATIC_PEERS" | cut -d/ -f5)
  timeout 5 bash -c "exec 3<>/dev/tcp/$host/$port" 2>/dev/null && ok "Network peer reachable" || bad "Cannot reach the network peer $host:$port (outgoing firewall?)"
fi

# Money
bond=$(cast call "$DISPUTE_GAME_FACTORY" 'initBonds(uint32)(uint256)' "${GAME_TYPE:-9}" --rpc-url "$L1_RPC_URL" 2>/dev/null | awk '{print $1}')
eth=$(cast balance "$ME" --rpc-url "$L1_RPC_URL" 2>/dev/null || echo 0)
if [ -n "$bond" ] && [ "$bond" != 0 ] && awk -v e="$eth" -v b="$bond" 'BEGIN { exit !(e + 0 >= 3 * b) }'; then
  ok "Wallet has $(cast from-wei "$eth") Sepolia ETH"
else
  bad "Wallet has $(cast from-wei "$eth") Sepolia ETH. Keep at least 0.03 (each claim locks a bond of 0.008 ETH); 0.05 is comfortable"
fi
nila=$(cast balance "$ME" --rpc-url "$RPC" 2>/dev/null || echo 0)
[ "$nila" != 0 ] && ok "Wallet has $(cast from-wei "$nila") NILA for fees" || bad "Wallet has no NILA left for fees"
st=$(cast call "$VALIDATOR_REGISTRY" 'statusOf(address)(uint8)' "$ME" --rpc-url "$RPC" 2>/dev/null || echo 0)
[ "$st" = 1 ] && ok "You are an active validator" || bad "This wallet is not an active validator yet: stake on the validator platform first"

echo
if [ "$fail" = 0 ]; then echo "All good. Start with: docker compose up -d"; else echo "Fix the FAIL lines, then run ./check.sh again."; exit 1; fi
