#!/usr/bin/env bash
# Team only. Builds the image the node and validator folders use.
#   bash build.sh <folder with the binaries> [image name]
# The folder needs: mc-reth mc-node mc-proposer mc-challenger cannon kona-host (cast is taken from Foundry).
set -euo pipefail
BIN="$(cd "${1:?usage: bash build.sh <binaries folder> [image name]}" && pwd)"; IMAGE="${2:-nila-community:local}"
cd "$(dirname "$0")"
CTX=$(mktemp -d); trap 'rm -rf "$CTX"' EXIT
mkdir "$CTX/bin"
for b in mc-reth mc-node mc-proposer mc-challenger cannon kona-host; do
  [ -x "$BIN/$b" ] || { echo "missing: $BIN/$b" >&2; exit 1; }; cp "$BIN/$b" "$CTX/bin/"
done
CAST="$(command -v cast || true)"; [ -x "$BIN/cast" ] && CAST="$BIN/cast"
[ -n "$CAST" ] || { echo "cast (Foundry) not found" >&2; exit 1; }; cp "$CAST" "$CTX/bin/cast"
cp -R Dockerfile entrypoint.sh health-check.sh licenses "$CTX/"
docker build -t "$IMAGE" "$CTX"
echo "Built $IMAGE. To publish: docker tag $IMAGE <registry>/<name>:<tag> && docker push <registry>/<name>:<tag>"
echo "Then put that name in KIT_IMAGE in node/.env and validator/.env"
