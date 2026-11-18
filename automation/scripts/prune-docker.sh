#!/usr/bin/env bash
# Remove unused Docker data (stopped containers, dangling images, unused networks, build cache).
# Named volumes are NOT removed. Shows what it will do and asks first.
set -euo pipefail
docker system df
read -r -p "Run 'docker system prune' now? [y/N] " ans
[ "$ans" = "y" ] && docker system prune
