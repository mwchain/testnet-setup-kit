#!/usr/bin/env bash
# Starts your validator. It downloads the programs from the GitHub release (the first time and after updates),
# builds the validator on this machine, checks your setup, and starts only if every check is OK.
# Safe to run again at any time.
#   ./start.sh              start everything
#   ./start.sh --sync-only  start only the node (no wallet key needed): to sync before you stake, or before a move
set -euo pipefail
cd "$(dirname "$0")"
SYNC_ONLY=false; [ "${1:-}" = --sync-only ] && SYNC_ONLY=true
if [ ! -f validator.key.env ]; then
  $SYNC_ONLY || { echo "Create validator.key.env first: cp validator.key.env.example validator.key.env"; exit 1; }
  cp validator.key.env.example validator.key.env   # docker compose needs the file to exist; the key is not used yet
fi
../image/get-binaries.sh mc-reth mc-node mc-proposer mc-challenger cannon kona-host cast
docker compose build
../image/move-old-data.sh nila-validator mindchain-validator mindchain-validator:local
if $SYNC_ONLY; then
  docker compose up -d mc-reth mc-node
  echo "Your node is syncing (no proposer, no challenger). Check on it with: ./status.sh"
  exit 0
fi
./check.sh
docker compose up -d
echo "Your validator is starting. Check on it with: ./status.sh"
