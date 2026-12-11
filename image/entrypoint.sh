#!/usr/bin/env bash
# Starts one validator service: reth | node | proposer | challenger.
# The flags are the same ones Mindchain-Scripts/run/*.sh uses on the team's machines.
set -euo pipefail
svc="${1:?usage: entrypoint reth|node|proposer|challenger}"

need() {
  [ -n "${!1:-}" ] || { echo "ERROR: $1 is not set (see node.env / validator.env)" >&2; exit 1; }
  case "${!1}" in *YOUR-*) echo "ERROR: $1 still has the placeholder value: edit node.env / validator.env" >&2; exit 1 ;; esac
}
JWT=/data/shared/jwt.txt

case "$svc" in
  reth)
    mkdir -p /data/shared
    if [ ! -s "$JWT" ]; then head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$JWT"; chmod 600 "$JWT"; fi
    # No discovery (this chain has no bootnodes): the peers come from RETH_TRUSTED_PEERS.
    # RETH_HTTP_API: validators add "debug" (the challenger builds proofs with debug_executePayload / debug_dbGet).
    # RETH_PRUNE_ARGS: the node is NOT an archive node. Default --full keeps only recent state; a validator
    # sets a longer history in validator.env. Set it to an empty value only if you really want an archive node.
    args=(node --chain=/chain/genesis.json --datadir=/data/reth
      --http --http.addr=0.0.0.0 --http.port=8545 --http.api="${RETH_HTTP_API:-eth,net,web3}"
      --authrpc.addr=0.0.0.0 --authrpc.port=8551 --authrpc.jwtsecret="$JWT"
      --port=30303 --disable-discovery --rollup.disable-tx-pool-gossip)
    # shellcheck disable=SC2206  # RETH_PRUNE_ARGS holds several flags: split on purpose
    args+=(${RETH_PRUNE_ARGS---full})
    [ -n "${RETH_TRUSTED_PEERS:-}" ] && args+=(--trusted-peers="$RETH_TRUSTED_PEERS")
    [ -n "${SEQUENCER_RPC_URL:-}" ] && args+=(--rollup.sequencer="$SEQUENCER_RPC_URL")
    [ -n "${P2P_ADVERTISE_IP:-}" ] && args+=(--nat="extip:$P2P_ADVERTISE_IP")
    exec mc-reth "${args[@]}"
    ;;

  node)
    need L1_RPC_URL; need L1_BEACON_URL
    for _ in $(seq 1 60); do [ -s "$JWT" ] && break; sleep 2; done
    [ -s "$JWT" ] || { echo "ERROR: $JWT not created by mc-reth" >&2; exit 1; }
    # Verifier: derives the chain from L1 itself and never builds blocks. Never use --l2.follow.source here.
    args=(--l1="$L1_RPC_URL" --l1.rpckind="${L1_RPC_KIND:-standard}" --l1.beacon="$L1_BEACON_URL"
      --l2=http://mc-reth:8551 --l2.jwt-secret="$JWT" --l2.enginekind=reth
      --rollup.config=/chain/rollup.json --verifier.l1-confs=4 --syncmode="${SYNC_MODE:-consensus-layer}"
      --rpc.addr=0.0.0.0 --rpc.port=8547 --safedb.path=/data/node/safedb
      --metrics.enabled --metrics.port=7300
      --p2p.listen.ip=0.0.0.0 --p2p.listen.tcp=9222 --p2p.listen.udp=9222
      --p2p.priv.path=/data/node/p2p_node_key.txt --p2p.no-discovery
      --p2p.discovery.path=/data/node/discovery_db --p2p.peerstore.path=/data/node/peerstore_db)
    [ "${L1_BEACON_IGNORE:-false}" = true ] && args+=(--l1.beacon.ignore)   # local test L1 (anvil) only
    [ -n "${P2P_STATIC_PEERS:-}" ] && args+=(--p2p.static="$P2P_STATIC_PEERS")
    [ -n "${P2P_ADVERTISE_IP:-}" ] && args+=(--p2p.advertise.ip="$P2P_ADVERTISE_IP")
    exec mc-node "${args[@]}"
    ;;

  proposer)
    need L1_RPC_URL; need DISPUTE_GAME_FACTORY; need VALIDATOR_PRIVATE_KEY
    export OP_PROPOSER_PRIVATE_KEY="$VALIDATOR_PRIVATE_KEY"
    unset VALIDATOR_PRIVATE_KEY
    exec mc-proposer --l1-eth-rpc="$L1_RPC_URL" --superroot-rpcs=http://mc-node:8547 \
      --game-factory-address="$DISPUTE_GAME_FACTORY" --game-type="${GAME_TYPE:-9}" \
      --proposal-interval="${PROPOSAL_INTERVAL:-6h}" --wait-node-sync=true \
      --rpc.addr=0.0.0.0 --rpc.port=8560
    ;;

  challenger)
    need L1_RPC_URL; need L1_BEACON_URL; need DISPUTE_GAME_FACTORY; need VALIDATOR_PRIVATE_KEY
    [ -s /chain/prestate.bin.gz ] || { echo "ERROR: /chain/prestate.bin.gz is missing from the kit" >&2; exit 1; }
    export OP_CHALLENGER_PRIVATE_KEY="$VALIDATOR_PRIVATE_KEY"
    unset VALIDATOR_PRIVATE_KEY
    exec mc-challenger --l1-eth-rpc="$L1_RPC_URL" --l1-beacon="$L1_BEACON_URL" \
      --l2-eth-rpc=http://mc-reth:8545 --superroot-rpc=http://mc-node:8547 \
      --game-factory-address="$DISPUTE_GAME_FACTORY" --game-types=super-cannon-kona \
      --datadir=/data/challenger \
      --cannon-bin=/usr/local/bin/cannon --cannon-kona-server=/usr/local/bin/kona-host \
      --cannon-kona-prestate=/chain/prestate.bin.gz \
      --rollup-config=/chain/rollup.json --l2-genesis=/chain/genesis.json --depset-config=/chain/depset.json
    ;;

  *)
    echo "unknown service: $svc (use reth, node, proposer or challenger)" >&2
    exit 1
    ;;
esac
