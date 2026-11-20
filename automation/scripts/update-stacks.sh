#!/usr/bin/env bash
# Update compose stacks: pull newer images, recreate changed containers, prune old images.
# Usage: automation/scripts/update-stacks.sh [stack-dir ...]
#   no arguments: every stack, including Immich
#   explicit:     automation/scripts/update-stacks.sh compose/files/immich
# Immich sometimes has breaking releases: skim its release notes before running
# (see docs/runbooks/update-stacks.md).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
default_stacks=(
  compose/network
  compose/ops
  compose/ops/homeassistant
  compose/media/jellyfin
  compose/media
  compose/media/books
  compose/files/immich
  compose/files/nextcloud
)

stacks=("$@")
[ "${#stacks[@]}" -gt 0 ] || stacks=("${default_stacks[@]}")

for s in "${stacks[@]}"; do
  dir="$root/$s"
  if [ ! -f "$dir/compose.yaml" ]; then
    echo "skip $s (no compose.yaml)"
    continue
  fi
  echo "==> $s"
  (
    cd "$dir"
    echo "-- versions before:"
    docker compose images
    docker compose pull
    docker compose up -d
  )
done

docker image prune -f
echo
docker ps --format 'table {{.Names}}\t{{.Status}}'
