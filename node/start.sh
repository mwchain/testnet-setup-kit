#!/usr/bin/env bash
# Starts your node. It downloads the programs from the GitHub release (the first time and after updates),
# builds the node on this machine, and starts it. Safe to run again at any time.
set -euo pipefail
cd "$(dirname "$0")"
../image/get-binaries.sh mc-reth mc-node
docker compose build
../image/move-old-data.sh nila-node mindchain-node mindchain-node:local
docker compose up -d
echo "Your node is starting. Check on it with: ./status.sh"
