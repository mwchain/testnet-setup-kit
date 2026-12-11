#!/usr/bin/env bash
# Downloads the programs a kit needs from the GitHub release and checks each one against its checksum.
#   get-binaries.sh <program> [<program> ...]
set -euo pipefail
cd "$(dirname "$0")"
TAG=$(cat RELEASE)
BASE="${MINDCHAIN_RELEASE_URL:-https://github.com/mwchain/testnet-setup-kit/releases/download/$TAG}"
mkdir -p bin && cd bin

# Tries 3 times. Gives up on a connection that does nothing for 30 seconds, so it never hangs.
fetch() { # <url> <output file>
  for _ in 1 2 3; do
    curl -fL --connect-timeout 20 --speed-limit 10000 --speed-time 30 --progress-bar -o "$2" "$1" && return 0
    sleep 3
  done
  return 1
}

fetch "$BASE/SHA256SUMS" SHA256SUMS 2>/dev/null || { echo "ERROR: cannot download $BASE/SHA256SUMS (no internet, or the release does not exist)" >&2; exit 1; }
for f in "$@"; do
  want=$(awk -v f="$f" '$2 == f { print $1 }' SHA256SUMS)
  [ -n "$want" ] || { echo "ERROR: $f is not part of release $TAG" >&2; exit 1; }
  if [ -f "$f" ] && [ "$(sha256sum "$f" | cut -d' ' -f1)" = "$want" ]; then echo "have        $f"; continue; fi
  echo "downloading $f"
  fetch "$BASE/$f" "$f.part" || { rm -f "$f.part"; echo "ERROR: cannot download $f" >&2; exit 1; }
  [ "$(sha256sum "$f.part" | cut -d' ' -f1)" = "$want" ] || { rm -f "$f.part"; echo "ERROR: $f does not match its checksum" >&2; exit 1; }
  mv "$f.part" "$f"; chmod +x "$f"
done
