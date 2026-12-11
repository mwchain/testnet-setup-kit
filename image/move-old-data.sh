#!/usr/bin/env bash
# One-time move from the kit's old Docker names to the new ones, so nobody has to sync again.
#   move-old-data.sh <old project> <new project> <image>
# If the old project still has containers, it stops them (that frees ports 8545 and 8547).
# It copies each old volume into a new volume of the same kind, then deletes the old volume.
# It does nothing when there is no old data, or when the new project already has data.
set -euo pipefail
OLD=$1 NEW=$2 IMAGE=$3

old_volumes=$(docker volume ls -q --filter "label=com.docker.compose.project=$OLD")
old_containers=$(docker ps -aq --filter "label=com.docker.compose.project=$OLD")
[ -z "$old_volumes$old_containers" ] && exit 0
if [ -n "$(docker volume ls -q --filter "label=com.docker.compose.project=$NEW")" ]; then
  echo "Note: old data from '$OLD' is still on this server, but '$NEW' already has data, so it is not moved."
  echo "      When you no longer need it: docker volume rm $old_volumes"
  exit 0
fi

echo "Moving your data from the old name '$OLD' to '$NEW' (one time only)..."
if [ -n "$old_containers" ]; then
  docker stop -t 120 $old_containers >/dev/null
  docker rm $old_containers >/dev/null
fi
docker network rm "${OLD}_default" >/dev/null 2>&1 || true

# If a copy fails (for example the disk is full), remove the half-made new volumes and keep the old ones,
# so the next ./start.sh tries again.
created=""
trap '[ -n "$created" ] && docker volume rm $created >/dev/null; echo "The move failed. Your old data is untouched. Fix the error above and run ./start.sh again."' ERR
for old in $old_volumes; do
  v=$(docker volume inspect -f '{{ index .Labels "com.docker.compose.volume" }}' "$old")
  new="${NEW}_$v"
  echo "  $old -> $new"
  docker volume create --label "com.docker.compose.project=$NEW" --label "com.docker.compose.volume=$v" "$new" >/dev/null
  created="$created $new"
  docker run --rm --user 0 --entrypoint cp -v "$old:/from:ro" -v "$new:/to" "$IMAGE" -a /from/. /to/
done
trap - ERR
docker volume rm $old_volumes >/dev/null
docker image rm "$OLD:local" >/dev/null 2>&1 || true
echo "Done: your data is now under '$NEW'."
