#!/usr/bin/env bash
# Downloads the programs a kit needs from the GitHub release and checks each one against its checksum.
#   get-binaries.sh <program> [<program> ...]
set -euo pipefail
cd "$(dirname "$0")"
TAG=$(cat RELEASE)
BASE="${NILA_RELEASE_URL:-https://github.com/mwchain/testnet-setup-kit/releases/download/$TAG}"
mkdir -p bin && cd bin
curl -fsSL --retry 3 -o SHA256SUMS "$BASE/SHA256SUMS" || { echo "ERROR: cannot download $BASE/SHA256SUMS" >&2; exit 1; }
for f in "$@"; do
  want=$(awk -v f="$f" '$2 == f { print $1 }' SHA256SUMS)
  [ -n "$want" ] || { echo "ERROR: $f is not part of release $TAG" >&2; exit 1; }
  if [ -f "$f" ] && [ "$(sha256sum "$f" | cut -d' ' -f1)" = "$want" ]; then echo "have        $f"; continue; fi
  echo "downloading $f"
  curl -fL --retry 3 --progress-bar -o "$f.part" "$BASE/$f"
  [ "$(sha256sum "$f.part" | cut -d' ' -f1)" = "$want" ] || { rm -f "$f.part"; echo "ERROR: $f does not match its checksum" >&2; exit 1; }
  mv "$f.part" "$f"; chmod +x "$f"
done
