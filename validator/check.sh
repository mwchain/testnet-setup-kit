#!/usr/bin/env bash
# Checks that this server is ready to run your validator. Run it before "docker compose up -d".
cd "$(dirname "$0")" || exit 1
[ -f validator.key.env ] || { echo "Create validator.key.env first: cp validator.key.env.example validator.key.env"; exit 1; }
exec docker compose run --rm --no-deps --entrypoint health-check mc-proposer
