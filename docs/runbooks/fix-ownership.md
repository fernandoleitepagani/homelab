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
Done successfully on 2026-11-26. Bind-mounted data and named volumes are kept. This causes downtime and re-downloads every image.

1. Back up into a private folder on another filesystem than Docker's (it will contain secrets; never commit it):
   ```
   umask 077; mkdir -p ~/docker-repair-backup && cd ~/docker-repair-backup
   docker exec nextcloud_db pg_dump -U nextcloud nextcloud | gzip > nextcloud.sql.gz
   docker exec immich_postgres sh -c 'pg_dumpall -U "$POSTGRES_USER"' | gzip > immich.sql.gz
   docker inspect $(docker ps -aq) > containers-inspect.json      # image digests and settings of every container
   docker images --digests > images.txt
   ```
   Check each dump ends with "dump complete". Archive any named volume you care about. For projects whose compose file is missing, `containers-inspect.json` is the only record of their settings.
2. To repair without upgrading, check that each image digest in use can still be downloaded: `docker buildx imagetools inspect <repo>@<digest>`. Images built locally cannot be pulled again.
3. Remove all containers and images. **Never add `--volumes`**, and never use `down -v`:
   ```
   docker stop $(docker ps -aq) && docker rm $(docker ps -aq)
   docker system prune -a && docker builder prune -a
   sudo ctr -n moby snapshots ls     # must list nothing; if not, stop here
   ```
4. Reset ownership while the daemons are stopped:
   ```
   sudo systemctl stop docker.socket docker containerd
   findmnt -rno TARGET | grep -E '^/srv/(docker|containerd)'    # must print nothing
   sudo chown -R -h root:root /srv/containerd
   sudo find /srv/docker -xdev -path '/srv/docker/volumes/*/_data' -prune -o -exec chown -h root:root {} +
   sudo chown root:root /srv /srv/lost+found && sudo chmod 755 /srv && sudo chmod 700 /srv/lost+found
   sudo systemctl start containerd docker
   ```
5. Fix named volumes separately: give each back to the user its image runs as (`docker run --rm --entrypoint id <image> <user>`; check before removing the image, and do not guess).
6. Pull each image by the saved digest and re-tag it with the name used in compose (`docker pull repo@digest && docker tag repo@digest repo:tag`), then `make up`. A plain `make up` without this step upgrades the `latest` images (read `update-stacks.md` first).
7. Verify: `automation/scripts/check-ownership.sh`, `docker ps`, open each service, and after 5 minutes check that Nextcloud's cron has run (`docker exec -u www-data nextcloud php occ setupchecks`).

The old Supabase project on this server is no longer used (2026-11-26) and was not restored.
