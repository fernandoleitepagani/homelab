# Server prep and deployment checklist (living document)

**Keep this file current.** Tick a box and add a line to the log (part E) every time something is done on the server, and add new steps here when a new stack or setting is introduced. It doubles as the record of what the server really looks like.

Legend: `[ ]` not done, `[x]` done. Last reviewed: 2026-11-17 (nothing below has been done on the server yet).

## A. Server prep (do once, in order)

- [ ] **1. Move Docker's data-root to `/srv/docker`.** Follow `host/docker/README.md`; verify `docker info | grep 'Docker Root Dir'` prints `/srv/docker`. The same `daemon.json` also sets log rotation.
- [ ] **2. NVIDIA container toolkit** (needed for Jellyfin's `runtime: nvidia`):
  ```
  sudo pacman -S --needed nvidia-container-toolkit
  sudo nvidia-ctk runtime configure --runtime=docker   # merges into daemon.json; keep data-root and log settings
  sudo systemctl restart docker
  docker run --rm --gpus all nvidia/cuda:12.4.1-base-ubuntu22.04 nvidia-smi   # must show the RTX 3050 Ti
  ```
- [ ] **3. Create the folders:**
  ```
  sudo mkdir -p /srv/data/immich/{library,postgres,model-cache} /srv/data/{grafana,uptime-kuma} /srv/data/nextcloud/{db,html,data}
  sudo mkdir -p /srv/data/{jellyfin/config,jellyfin/cache,qbittorrent,prowlarr,sonarr,radarr,bazarr,seerr,audiobookshelf/config,audiobookshelf/metadata,calibre-web-automated}
  sudo mkdir -p /srv/media/{torrents,movies,tv_shows,audiobooks,podcasts} /srv/media/books/{library,ingest}
  sudo chown -R $USER:$USER /srv/data /srv/media
  sudo chown -R 33:33 /srv/data/nextcloud/html /srv/data/nextcloud/data   # Nextcloud runs as www-data (uid 33)
  ```
  Do not change the ownership of `/srv/data/immich/postgres` after Immich has started (Postgres manages its own permissions; its container user is 999).
- [ ] **4. Create each stack's `.env`** from its `.env.example` (`.env` files are git-ignored; never commit them):
  ```
  cd compose/files/immich  && cp .env.example .env   # DB_PASSWORD (openssl rand -hex 16)
  cd compose/files/nextcloud && cp .env.example .env  # set the passwords
  cd compose/network       && cp .env.example .env   # GRAFANA_PASSWORD, PUID/PGID
  cd compose/ops           && cp .env.example .env   # PUID/PGID (./homepage must belong to this user)
  cd compose/media         && cp .env.example .env   # PUID/PGID: id -u && id -g
  cd compose/media/books   && cp .env.example .env   # same values (or: ln -s ../.env .env)
  ```
- [ ] **5. Get the repo on the server:** push from the laptop (`git push`), then on the server `git clone git@github.com:fernandoleitepagani/homelab.git` (needs a GitHub key or HTTPS login on the server).

## B. Deploy the stacks, in order
For each: `cd` into the folder, `docker compose config`, `docker compose up -d`, `docker compose logs -f`, then open the URL.

- [ ] **1. Immich** (`compose/files/immich`): `http://omarchy-tower:2283`. Create the admin account, connect the phone app, check the scheduled database backup job is enabled.
- [ ] **2. Nextcloud** (`compose/files/nextcloud`): `http://omarchy-tower:8082`; first start takes a minute (`docker compose logs -f app`).
- [ ] **3. Jellyfin** (`compose/media/jellyfin`): `http://omarchy-tower:8096`.
- [ ] **4. Media stack** (`compose/media`): qBittorrent 8080, Prowlarr 9696, Sonarr 8989, Radarr 7878, Bazarr 6767, Seerr 5055.
- [ ] **5. Books** (`compose/media/books`): Audiobookshelf 13378, Calibre-Web-Automated 8083.
- [ ] **6. Grafana and Uptime Kuma** (`compose/network`): Grafana 3000, Uptime Kuma 3001.
- [ ] **7. Homepage** (`compose/ops`): `http://omarchy-tower:3002`.

## C. Configure the apps after first start
- [ ] Jellyfin: add the libraries (`/movies`, `/tv_shows`), Dashboard > Playback > enable NVENC; check with `nvidia-smi` while transcoding.
- [ ] Radarr / Sonarr: root folders `/data/movies` and `/data/tv_shows`; add qBittorrent as `qbittorrent:8080`; connect Prowlarr as `prowlarr:9696`.
- [ ] qBittorrent: speed limits (WiFi only), strong WebUI password, default save path `/data/torrents`.
- [ ] Seerr: connect Jellyfin, Radarr, Sonarr.
- [ ] CWA: change the default login immediately.
- [ ] Nextcloud: Background jobs = Cron; install Calendar, Contacts, Tasks, Notes; fix the Overview warnings (see its README).
- [ ] Uptime Kuma: add an HTTP monitor per service.
- [ ] Grafana: add a data source when one exists.

## D. Still pending (as of 2026-11-17; update as items are done)
| Area | Item |
|---|---|
| Server (blocks everything) | Part A steps 1-5 |
| Deploy | Part B: Immich, Nextcloud, Jellyfin, media, books, Grafana and Uptime Kuma, Homepage |
| After deploying | Part C: configure the apps |
| Tailscale | Disable key expiry for the laptop and phone (`docs/remote-access.md`); the server is done |
| Repo | Commit the pending changes; push the unpushed local commits |
| Decisions | Grafana data source |
| Tailscale ACL | Decide whether to restrict which devices can reach which (default: every device reaches everything) |
| Remote development | tmux, editor (Neovim/Helix) and Claude Code on the server; dev containers (`devcontainers/` is a stub); agent sandbox with a scoped GitHub token |
| To verify on first run | Homepage icon name for Seerr, Homepage allowed-hosts value for the URL you actually use |
| Later | Home Assistant, AI-memory server, VPN for qBittorrent (Gluetun is commented out), Ansible roles, cloud gaming (Sunshine/Moonlight) |
| Not planned for now | Samba, FileBrowser, FreshRSS, Syncthing, Caddy, Lidarr/Navidrome, NZBGet |

## E. Log (newest first; add a line when you do something)
| Date | What | Notes |
|---|---|---|
| 2026-11-17 | Checklist created | nothing done on the server yet |
