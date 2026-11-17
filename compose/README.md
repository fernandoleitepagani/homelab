# compose/

All services run as Docker Compose stacks. One folder per stack, one `compose.yaml` per folder. Files are written by hand (learning goal), drafted on the laptop, committed, then pulled onto the server.

## How Compose works (quick reference)
- `compose.yaml` has a top-level `services:` map; each entry is one container (`image`, `ports`, `volumes`, `environment`, `restart`).
- `docker compose config` validates the file and prints it with variables filled in. Run it after every edit.
- `docker compose up -d` creates/starts, `ps` lists, `logs -f <service>` follows logs, `down` removes containers (data in bind-mounted folders stays).
- Containers are disposable; anything worth keeping lives in a bind mount.
- Compose finds `compose.yaml` in the current folder without `-f`, and reads `.env` from that same folder, so each stack has its own `.env` (copy from `.env.example`).

## Layout and what each stack is for
| Path | Services | Status | Why this grouping |
|---|---|---|---|
| `files/immich/` | Immich (server, machine-learning, Postgres, Redis) | **written** (order 1) | Own file: several containers, own database, heavy |
| `network/` | Pi-hole | **written** (order 2) | DNS for the tailnet. Grafana and Uptime Kuma are planned here, not written |
| `media/jellyfin/` | Jellyfin | written | Own file: needs the GPU; restarting the arr apps must not interrupt streaming |
| `media/compose.yaml` | qBittorrent, Prowlarr, Sonarr, Radarr, Bazarr, Seerr (Gluetun commented out) | written | One file so the apps share a network and reach each other by service name |
| `media/books/` | Audiobookshelf, Calibre-Web-Automated | written | Small, independent apps |
| `files/` | Syncthing, Samba | not written | FileBrowser and FreshRSS were dropped (to be replaced, TBD). Samba may need host networking |
| `ops/` | Homepage, Home Assistant | not written | Home Assistant is planned, not being implemented now |
| `ai-memory/` | TBD | later | Needs a spec |

Implementation order: **1. Immich, 2. Pi-hole**, then the rest (Jellyfin, media, books, Syncthing/Samba, Grafana/Uptime Kuma, Homepage/Home Assistant).

## Conventions and reasons
- **`compose.yaml`** (not `docker-compose.yml`): the name the Compose spec prefers; found without `-f`.
- **`latest` image tags** (user choice). Exception: Immich's Redis and Postgres images are pinned by digest, as in the official file, because Immich needs that exact Postgres build.
- **Media mounts are read-write** (user choice): Jellyfin must be able to delete movies from its interface. The library is therefore a backup priority.
- **One shared `/data` mount** (`/srv/media:/data`) in qBittorrent, Sonarr, Radarr and Bazarr, so downloads and library are on one filesystem and imports are hardlinks, not copies.
- **No usenet, no music:** NZBGet, Lidarr and Navidrome were dropped.
- **No Caddy:** dropped. Services are reached directly by `http://omarchy-tower:<port>` over Tailscale.
- **No VPN for now (user choice):** Gluetun is kept commented out in `media/compose.yaml` with instructions to re-enable it. qBittorrent runs directly, so peers see the home IP. Set speed limits (the server is WiFi only) and keep its WebUI on Tailscale.
- **Secrets never in git:** passwords (Immich DB, Pi-hole) live in untracked `.env` files; only `.env.example` is committed. Paths are not secret and are written directly in the YAML.
- **Service data under `/srv/data/<service>`**, media under `/srv/media`.
- **Tailscale and SSH stay on the host**, not in Docker.
- **Bind mounts need a leading `/` (or `./`).** `srv/data/x:/config` without it is read as a named volume and fails.

## Storage
The 2 TB SSD is formatted and mounted at `/srv`. The OS stays on the 128 GB system SSD. Docker's `data-root` moves to `/srv/docker` (see `host/docker/`), so images and layers do not fill the small disk. Config and databases go in `/srv/data`, media in `/srv/media`, backups in `/srv/backups`.

## Immich, not Nextcloud
Immich is a photo/video library. Syncthing and Samba already cover file sync and access, so Nextcloud would mostly duplicate them and add maintenance. Revisit only for calendar/contacts or collaborative document editing.
