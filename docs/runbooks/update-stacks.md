# Runbook: update the stacks

All images use `latest` (Uptime Kuma uses `:2`), so nothing updates by itself. Update by hand, roughly **monthly**, or sooner after a security advisory for something you run. Omarchy/OS updates are handled separately and are out of scope here.

## Routine (about 10 minutes)
1. **Check disk space:** `df -h /srv` (images are re-downloaded before old ones are pruned).
2. **Get the latest repo:** `cd ~/homelab && git pull`.
3. **Update everything (Immich included):**
   ```
   automation/scripts/update-stacks.sh          # or: make update
   ```
   It prints each stack's image versions *before* the pull (copy them if you want to roll back), pulls, recreates changed containers, then prunes old images.
4. **Immich is part of the default run, and it is the risky one:** it sometimes ships breaking changes. Before step 3, skim https://github.com/immich-app/immich/releases and compare the official compose file (`https://github.com/immich-app/immich/releases/latest/download/docker-compose.yml`) with `compose/files/immich/compose.yaml`; if the Postgres/Redis images or settings changed, update ours first. To update only Immich: `automation/scripts/update-stacks.sh compose/files/immich`.
5. **Verify:** run `automation/scripts/check-ownership.sh`, open Homepage (`http://omarchy-tower:3000`) and Uptime Kuma (`http://omarchy-tower:3001`); check `docker ps` for restarting containers; `docker compose logs --tail 50 <service>` for any that look wrong.

## Roll back one service
Tags are `latest`, so pin the version you noted from the "versions before" output (a tag, or an image digest from `docker image ls --digests`) in that stack's `compose.yaml`, then `docker compose up -d`. Remove the pin when the problem is fixed upstream. If a database was migrated by the new version, rolling back the image alone may not work, and there is no backup to restore from.

## Notes
- Do not update everything right before you need the server.
- If `docker compose pull` fails for one image, the others still update on the next run; fix the name first.
