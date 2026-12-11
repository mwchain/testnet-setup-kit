#!/usr/bin/env bash
# Starts your validator. It downloads the programs from the GitHub release (the first time and after updates),
# builds the validator on this machine, checks your setup, and starts only if every check is OK.
# Safe to run again at any time.
set -euo pipefail
cd "$(dirname "$0")"
[ -f validator.key.env ] || { echo "Create validator.key.env first: cp validator.key.env.example validator.key.env"; exit 1; }
../image/get-binaries.sh mc-reth mc-node mc-proposer mc-challenger cannon kona-host cast
docker compose build
./check.sh
docker compose up -d
echo "Your validator is starting. Check on it with: ./status.sh"
