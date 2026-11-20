# Server prep and deployment checklist (living document)

**Keep this file current.** Tick a box and add a line to the log (part E) every time something is done on the server, and add new steps here when a new stack or setting is introduced. It doubles as the record of what the server really looks like.

Legend: `[ ]` not done, `[x]` done. Last reviewed: 2026-11-17 (nothing below has been done on the server yet).

## A. Server prep (do once, in order)

- [x] **1. Move Docker's data-root to `/srv/docker`.** Follow `host/docker/README.md`; verify `docker info | grep 'Docker Root Dir'` prints `/srv/docker`. The same `daemon.json` also sets log rotation.
- [x] **2. NVIDIA container toolkit** (needed for Jellyfin's `runtime: nvidia`):
  ```
  sudo pacman -S --needed nvidia-container-toolkit
  sudo nvidia-ctk runtime configure --runtime=docker   # merges into daemon.json; keep data-root and log settings
  sudo systemctl restart docker
  docker run --rm --gpus all nvidia/cuda:12.4.1-base-ubuntu22.04 nvidia-smi   # must show the RTX 3050 Ti
  ```
- [x] **3. Create the folders:**
  ```
  sudo mkdir -p /srv/data/immich/{library,postgres,model-cache} /srv/data/uptime-kuma /srv/data/nextcloud/{db,html,data}
  sudo mkdir -p /srv/data/{jellyfin/config,jellyfin/cache,qbittorrent,prowlarr,sonarr,radarr,bazarr,seerr,audiobookshelf/config,audiobookshelf/metadata,calibre-web-automated}
  sudo mkdir -p /srv/media/{torrents,movies,tv_shows,audiobooks,podcasts} /srv/media/books/{library,ingest}
  sudo chown -R $USER:$USER /srv/data /srv/media
  sudo chown -R 33:33 /srv/data/nextcloud/html /srv/data/nextcloud/data   # Nextcloud runs as www-data (uid 33)
  ```
  Do not change the ownership of `/srv/data/immich/postgres` after Immich has started (Postgres manages its own permissions; its container user is 999).
- [x] **4. Create each stack's `.env`** from its `.env.example` (`.env` files are git-ignored; never commit them):
  ```
  cd compose/files/immich  && cp .env.example .env   # DB_PASSWORD (openssl rand -hex 16)
  cd compose/files/nextcloud && cp .env.example .env  # set the passwords
  cd compose/network       && cp .env.example .env
  cd compose/ops           && cp .env.example .env   # PUID/PGID (./homepage must belong to this user)
  cd compose/media         && cp .env.example .env   # PUID/PGID: id -u && id -g
  cd compose/media/books   && cp .env.example .env   # same values (or: ln -s ../.env .env)
  ```
- [x] **5. Get the repo on the server:** push from the laptop (`git push`), then on the server `git clone git@github.com:fernandoleitepagani/homelab.git` (needs a GitHub key or HTTPS login on the server).

## B. Deploy the stacks, in order
For each: `cd` into the folder, `docker compose config`, `docker compose up -d`, `docker compose logs -f`, then open the URL.

- [x] **1. Immich** (`compose/files/immich`): `http://omarchy-tower:2283`. Create the admin account, connect the phone app, check the scheduled database backup job is enabled.
- [x] **2. Nextcloud** (`compose/files/nextcloud`): `http://omarchy-tower:8082`; first start takes a minute (`docker compose logs -f app`).
- [x] **3. Jellyfin** (`compose/media/jellyfin`): `http://omarchy-tower:8096`.
- [x] **4. Media stack** (`compose/media`): qBittorrent 8080, Prowlarr 9696, Sonarr 8989, Radarr 7878, Bazarr 6767, Seerr 5055.
- [x] **5. Books** (`compose/media/books`): Audiobookshelf 13378, Calibre-Web-Automated 8083.
- [x] **6. Uptime Kuma** (`compose/network`): `http://omarchy-tower:3001`.
- [x] **7. Homepage** (`compose/ops`): `http://omarchy-tower:3000`.
- [ ] **8. Home Assistant** (`compose/ops/homeassistant`, optional, not in use yet): `sudo mkdir -p /srv/data/homeassistant`, `cp .env.example .env`, `docker compose up -d`; `http://omarchy-tower:8123`. It is in the update script, so the first update run starts it.

## C. Configure the apps after first start
All done on 2026-11-18. Notes worth keeping (more in `compose/media/README.md`):
- [x] Jellyfin: libraries `/movies`, `/tv_shows`; NVENC enabled (GPU visible with `docker exec jellyfin nvidia-smi`).
- [x] Radarr / Sonarr: root folders `/data/movies` and `/data/tv_shows`; qBittorrent as `qbittorrent:8080`; Prowlarr as `prowlarr:9696`.
- [x] qBittorrent: own login; **default save path must be `/data/torrents`** (the default `/downloads` is not mounted and every torrent errors); excluded file names `*.exe` etc.
- [x] Prowlarr: authentication on first run; indexers added.
- [x] Seerr and Bazarr connected.
- [x] CWA default login changed; Audiobookshelf, Immich, Nextcloud (Cron, apps) set up.
- [x] Uptime Kuma monitors added.

## D. Still pending (as of 2026-11-18; update as items are done)
| Area | Item |
|---|---|
| Backups | Nothing is backed up yet (biggest open risk); needs a plan |
| qBittorrent | No VPN (Gluetun is commented out) |
| Updates | `latest` tags: read `update-stacks.md` before updating |
| LAN access | Optional ufw LAN rule (`host/README.md`); set passwords first, never on campus WiFi |
| On hold | tmux and Claude Code on the server |
| Later | AI-memory server, cloud gaming: plans in `docs/later-plans.md`; Home Assistant is written but not started |
| Backup disk | 1 TB HDD on the server: empty it, format it, mount it (e.g. `/srv/backup`), then plan the backups |
| Not planned for now | Samba, FileBrowser, FreshRSS, Syncthing, Caddy, Lidarr/Navidrome, NZBGet |

## E. Log (newest first; add a line when you do something)
| Date | What | Notes |
|---|---|---|
| 2026-11-20 | Home Assistant stack written (not deployed); dev containers and agent sandbox removed from the repo | |
| 2026-11-18 | App setup (part C) finished; media chain works end to end | qBittorrent errored until its default save path was `/data/torrents`; two fake `.exe` releases deleted and blocklisted; Prowlarr asked for authentication on first run |
| 2026-11-18 | Homepage reachable over Tailscale | Needed `ufw allow in on tailscale0` (Omarchy firewall blocks the web ports). Images had filled the OS disk: containerd storage moved to `/srv/containerd` (see `host/docker/README.md`). Nextcloud cron restarted after the containerd move |
| 2026-11-18 | All seven stacks started and Up (B 1-7); Jellyfin GPU check passed (`nvidia-smi` works in the container) | Bazarr first pull timed out on lscr.io, worked on retry. App setup (C) pending |
| 2026-11-18 | Part A steps 1-5 done; Tailscale key expiry disabled; stack start (B) in progress | GPU test and app setup pending |
| 2026-11-17 | Checklist created | nothing done on the server yet |
