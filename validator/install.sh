#!/usr/bin/env bash
# Downloads the validator programs from the GitHub release and builds your validator. Run it once.
# Run it again after "git pull" to update.
set -euo pipefail
cd "$(dirname "$0")"
../image/get-binaries.sh mc-reth mc-node mc-proposer mc-challenger cannon kona-host cast
docker compose build
echo "Done. Next: edit validator.env and validator.key.env, then run: ./check.sh"
