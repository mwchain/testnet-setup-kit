#!/usr/bin/env bash
# Downloads the node programs from the GitHub release and builds your node. Run it once.
# Run it again after "git pull" to update.
set -euo pipefail
cd "$(dirname "$0")"
../image/get-binaries.sh mc-reth mc-node
docker compose build
echo "Done. Next: edit node.env, then run: docker compose up -d"
