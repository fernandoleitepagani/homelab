# Runbook: repair ownership after a recursive chown on /srv

**Never run `chown -R` (or `chmod -R`) on `/srv`, `/srv/data`, `/srv/docker` or `/srv/containerd`.** `/srv` also holds Docker's data-root and containerd's image layers, and several services own their data as other users.

## What happened (2026-11-20, found 2026-11-26)
`sudo chown -R $USER:$USER /srv/` was run at 22:57. Effects:
- Nextcloud returned HTTP 503 ("data directory is invalid / not readable"): `data` (mode 770) belonged to uid 1000, but Nextcloud runs as uid 33. Containers still showed "Up". `config/` was repaired separately on 2026-11-26.
- Files in image layers (`/srv/containerd`) became uid 1000, and `chown` cleared their setuid/setgid bits. Restarting or recreating containers does **not** fix this; the images must be removed and pulled again.
- The Postgres entrypoints reset the ownership of their own database folders on restart.
- Named volumes under `/srv/docker/volumes` may be affected too.

## Check
```
automation/scripts/check-ownership.sh
```

## 1. Bring Nextcloud back
```
sudo chown -R 33:33 /srv/data/nextcloud/html /srv/data/nextcloud/data   # not db
docker restart nextcloud nextcloud_cron
docker exec -u www-data nextcloud php occ status
```

## 2. Rebuild the image store
Bind-mounted data and named volumes are kept. This causes downtime and re-downloads every image.

1. Dump the databases first (nothing else backs them up). Store the dumps outside Docker's folders and check that they are not empty:
   ```
   mkdir -p ~/db-dumps && chmod 700 ~/db-dumps
   docker exec nextcloud_db pg_dump -U nextcloud nextcloud > ~/db-dumps/nextcloud.sql
   docker exec immich_postgres sh -c 'pg_dumpall -U "$POSTGRES_USER"' > ~/db-dumps/immich.sql
   ```
2. Images are `latest`, so this is also an update: follow the Immich notes in `update-stacks.md`, and check that Nextcloud moves by at most one major version.
3. Remove **all** containers and images: `make down`, then `docker compose down` in any other project (`docker ps -a` must be empty). Then `docker system prune -a`. **Never add `--volumes`**, and never use `down -v`. Images built locally cannot be pulled again; check `docker images` first.
4. Check that no snapshots remain: `sudo ctr -n moby snapshots ls` should list none. If some remain, find what still uses them before going on.
5. Reset the now-empty store:
   ```
   sudo systemctl stop docker docker.socket containerd
   sudo chown -R root:root /srv/containerd
   sudo chmod 711 /srv/containerd
   sudo chown root:root /srv/lost+found && sudo chmod 700 /srv/lost+found
   sudo systemctl start containerd docker
   ```
6. `make up`, then run the check script and `docker ps`.

## 3. Named volumes
Look with `sudo ls -ln /srv/docker/volumes/*/_data`. If they belong to uid 1000, give them back to the user that the owning image runs as (for the Supabase database: check with `docker run --rm --entrypoint id <image> postgres`). Do not guess the uid.
