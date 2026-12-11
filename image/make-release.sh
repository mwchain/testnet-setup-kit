#!/usr/bin/env bash
# Team only. Collects the programs and their checksums into one folder to upload to the GitHub release.
#   bash make-release.sh <folder with the binaries> [output folder]
# The folder needs: mc-reth mc-node mc-proposer mc-challenger cannon kona-host (cast is taken from Foundry).
set -euo pipefail
BIN="$(cd "${1:?usage: bash make-release.sh <binaries folder> [output folder]}" && pwd)"
cd "$(dirname "$0")"
OUT="${2:-release-files}"; rm -rf "$OUT"; mkdir -p "$OUT"; OUT="$(cd "$OUT" && pwd)"
for b in mc-reth mc-node mc-proposer mc-challenger cannon kona-host; do
  [ -x "$BIN/$b" ] || { echo "missing: $BIN/$b" >&2; exit 1; }; cp "$BIN/$b" "$OUT/"
done
CAST="$(command -v cast || true)"; [ -x "$BIN/cast" ] && CAST="$BIN/cast"
[ -n "$CAST" ] || { echo "cast (Foundry) not found" >&2; exit 1; }; cp "$CAST" "$OUT/cast"
(cd "$OUT" && sha256sum mc-reth mc-node mc-proposer mc-challenger cannon kona-host cast > SHA256SUMS)
echo "Files ready in $OUT"
echo "Upload ALL of them (including SHA256SUMS) to a GitHub release with the tag: $(cat RELEASE)"
echo "GitHub: Releases > Draft a new release > choose tag $(cat RELEASE) > drag the files > Publish"
