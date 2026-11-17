# media/jellyfin

Media server for movies and TV, with NVENC hardware transcoding on the RTX 3050 Ti. No music in this setup.

**Status:** draft, tested on the laptop first. Not deployed to the server yet.

## What the file does
- `image: jellyfin/jellyfin` (official image), `restart: unless-stopped`.
- Port `8096/tcp` is the web UI. `7359/udp` is LAN auto-discovery (optional; not needed over Tailscale).
- Volumes: `/config` and `/cache` (bind mounts that must persist) and the media folders from `/srv/media`.
- GPU: `runtime: nvidia`, `NVIDIA_VISIBLE_DEVICES=all`, `NVIDIA_DRIVER_CAPABILITIES=compute,video,utility`. Requires `nvidia-container-toolkit` on the host. (The alternative is a `deploy.resources.reservations.devices` block; use only one.)

## Choices and reasons
| Choice | Reason |
|---|---|
| Own stack, separate from the arr/download file (`../compose.yaml`) | Restarting or updating the arr apps must not interrupt streaming |
| `JELLYFIN_PublishedServerUrl` removed | The draft pointed at a domain that is not this server's; a wrong value misleads clients. Reached at `http://omarchy-tower:8096` (Tailscale MagicDNS) |
| `extra_hosts` removed | Only needed for the healthcheck in host network mode, which is not used |
| Config and cache in `/srv/data/jellyfin/` | Metadata and cache grow large; they belong on the 2 TB disk, not the 128 GB system disk |
| Media mounted read-write (user choice) | Movies must be deletable from the Jellyfin interface. Tradeoff: a bug or compromise in Jellyfin could delete the library, so the library must be in the restic backups |
| Official image, not LinuxServer | Simplicity. `PUID/PGID` apply only to LinuxServer images; use `user: "<uid>:<gid>"` to avoid running as root |
| No custom hostname | Not needed. For later: `tailscale serve --bg 8096` (HTTPS) or a Pi-hole local DNS record in the `network` stack |

## Notes
- Libraries inside the container are `/movies` and `/tv_shows`, which are `/srv/media/movies` and `/srv/media/tv_shows` on the host. Radarr and Sonarr must use the same host folders as their root folders (`/data/movies`, `/data/tv_shows` inside their containers) so imports are hardlinks.
- Jellyfin runs as root (official image, no `user:`), so it can delete files created by the arr apps.

## Verify
```
docker compose config
docker compose up -d
docker compose logs -f jellyfin
```
Open `http://omarchy-tower:8096`, run the setup wizard, then Dashboard > Playback > enable NVENC. While transcoding, `nvidia-smi` should list a `jellyfin-ffmpeg` process. Create host folders as your user first (`mkdir -p`), or Docker creates them as root.
