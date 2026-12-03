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
| `network/` | Uptime Kuma | written | Uptime monitoring |
| `media/jellyfin/` | Jellyfin | written | Own file: needs the GPU; restarting the arr apps must not interrupt streaming |
| `media/compose.yaml` | qBittorrent, Prowlarr, Sonarr, Radarr, Bazarr, Seerr (Gluetun commented out) | written | One file so the apps share a network and reach each other by service name |
| `media/books/` | Audiobookshelf, Calibre-Web-Automated | written | Small, independent apps |
| `files/nextcloud/` | Nextcloud app, Postgres, Redis, cron | written | Official image + Compose over plain HTTP (AIO needs a domain and HTTPS) |
| `ops/` | Homepage | written | Homepage reads the other services |
| `ops/homeassistant/` | Home Assistant | written, running | Own stack: host networking for device discovery. No further setup planned for now |
| `ai-agent/` | Hermes Agent | written | Always-on personal agent gateway + persistent memory (`/srv/data/hermes`) |
| `ai-memory/` | akitaonrails/ai-memory | later | Plan in `docs/later-plans.md` |

Implementation order: **1. Immich**, then the other written stacks (Jellyfin, media, books, Uptime Kuma with `network`, Homepage last).

## Conventions and reasons
- **`compose.yaml`** (not `docker-compose.yml`): the name the Compose spec prefers; found without `-f`.
- **`latest` image tags** (user choice), except Uptime Kuma (`:2`, because `latest` is a different, older major version). Exceptions: Immich's Redis and Postgres images are pinned by digest, as in the official file, because Immich needs that exact Postgres build; Nextcloud's Postgres is pinned to major 16 (a major bump breaks the data dir).
- **Media mounts are read-write** (user choice): Jellyfin must be able to delete movies from its interface.
- **One shared `/data` mount** (`/srv/media:/data`) in qBittorrent, Sonarr, Radarr and Bazarr, so downloads and library are on one filesystem and imports are hardlinks, not copies.
- **No usenet, no music:** NZBGet, Lidarr and Navidrome were dropped.
- **No Caddy:** dropped. Services are reached directly by `http://omarchy-tower:<port>` over Tailscale.
- **No VPN for now (user choice):** Gluetun is kept commented out in `media/compose.yaml` with instructions to re-enable it. qBittorrent runs directly, so peers see the home IP. Set speed limits (the server is WiFi only); its WebUI is reachable from the home LAN and Tailscale, never forwarded to the internet.
- **Secrets never in git:** passwords (Immich DB, Nextcloud) live in untracked `.env` files; only `.env.example` is committed. Paths are not secret and are written directly in the YAML.
- **Service data under `/srv/data/<service>`**, media under `/srv/media`.
- **Tailscale and SSH stay on the host**, not in Docker.
- **Bind mounts need a leading `/` (or `./`).** `srv/data/x:/config` without it is read as a named volume and fails.

## Storage
The 2 TB SSD is formatted and mounted at `/srv`. The OS stays on the 128 GB system SSD. Docker's `data-root` moves to `/srv/docker` (see `host/docker/`), so images and layers do not fill the small disk. Config and databases go in `/srv/data`, media in `/srv/media`.

## Immich and Nextcloud
Both. Immich is the photo and video app. Nextcloud handles files, notes, calendar, contacts and tasks; do not use its photo features.
