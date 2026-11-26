#!/usr/bin/env bash
# Read-only check for ownership damage under /srv (see docs/runbooks/fix-ownership.md).
# Needs no sudo; changes nothing. Exit status 1 if something is wrong.
set -uo pipefail
fail=0

check() { # path expected-uid
  local uid
  uid="$(stat -c %u "$1" 2>/dev/null)" || { echo "skip  $1 (cannot stat)"; return; }
  if [ "$uid" = "$2" ]; then echo "ok    $1 (uid $uid)"
  else echo "FAIL  $1 is uid $uid, expected $2"; fail=1; fi
}

check /srv/data/nextcloud/html 33
check /srv/data/nextcloud/data 33
check /srv/data/nextcloud/db 70
check /srv/data/immich/postgres 999
check /srv/containerd 0
check /srv/docker 0

# Files inside images must stay owned by root. Probe /etc/passwd in each running container.
for c in $(docker ps --format '{{.Names}}'); do
  uid="$(docker exec "$c" stat -c %u /etc/passwd 2>/dev/null)" || continue
  [ "$uid" = 0 ] || { echo "FAIL  container $c: /etc/passwd is uid $uid (damaged image layers?)"; fail=1; }
done

exit "$fail"
