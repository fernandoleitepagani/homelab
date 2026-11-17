# compose/

All services run as Docker Compose stacks. One folder per stack, one `compose.yaml` per folder. Files are written by hand (learning goal), drafted on the laptop, committed, then copied to the server.

## How Compose works (quick reference)
- `compose.yaml` has a top-level `services:` map; each entry is one container (`image`, `ports`, `volumes`, `environment`, `restart`).
- `docker compose config` validates the file and prints it with variables filled in. Run it after every edit.
- `docker compose up -d` creates/starts, `ps` lists, `logs -f <service>` follows logs, `down` removes containers (data in bind-mounted folders stays).
- Containers are disposable; anything worth keeping lives in a bind mount.
- Compose finds `compose.yaml` in the current folder without `-f`.

## Layout and what each stack is for
| Path | Services | Why this grouping |
|---|---|---|
| `network/` | Caddy, Pi-hole | Entry and DNS layer other stacks depend on |
| `media/jellyfin/` | Jellyfin | Own file: needs the GPU; restarting the arr apps must not interrupt streaming |
| `media/compose.yaml` | qBittorrent, Sonarr, Radarr, Prowlarr, Bazarr, Seerr (Gluetun commented out) | One file so the apps share a network and reach each other by service name (`qbittorrent:8080`, `prowlarr:9696`). Requests app is Seerr (successor to Jellyseerr) |
| `media/books/` | Audiobookshelf, Calibre-Web-Automated | Small, independent apps |
| `files/` | Syncthing, FileBrowser, Samba, FreshRSS | Small file/doc utilities. Samba may need host networking and could move to its own file |
| `files/immich/` | Immich (server, machine-learning, Postgres, Redis) | Own file: several containers, heavy, own database |
| `ops/` | Homepage | Reads the other services, so it comes last |
| `ai-memory/` | TBD | Waiting for a spec |

Build order: `network`, `media/jellyfin`, `media/compose.yaml`, `media/books`, `files`, `files/immich`, `ops`.

## Conventions and reasons
- **`compose.yaml`** (not `docker-compose.yml`): the name the Compose spec prefers; found without `-f`.
- **Pin image tags** once a service works. `latest` can change under you on an update.
- **Media mounts are read-write** (user choice): Jellyfin must be able to delete movies from its interface. The library is therefore a backup priority.
- **One shared `/data` mount** (`/srv/media:/data`) in qBittorrent, Sonarr, Radarr and Bazarr, so downloads and library are on one filesystem and imports are hardlinks, not copies.
- **No usenet:** NZBGet was dropped; usenet is not in the plan.
- **No VPN for now (user choice):** Gluetun is kept commented out in `media/compose.yaml` with instructions to re-enable it. qBittorrent runs directly, so peers see the home IP and the home ISP can see the traffic. Reasons: no VPN provider chosen yet, and free VPNs are unsuitable (P2P blocked, no port forwarding). Because there is no router access, incoming torrent connections are limited either way. Set speed limits in qBittorrent (the server is WiFi only) and keep its WebUI on Tailscale.
- **Secrets never in git:** VPN credentials, API keys, database passwords go in untracked files (`.env` is git-ignored; commit only `.env.example`). Paths are not secret and are written directly in the YAML.
- **Paths written directly, not as variables** (user choice): simple and readable for a single server. Cost: change every file if a path moves.
- **Shared network** (`proxy`, created once with `docker network create proxy`, `external: true` in each stack) so Caddy can reach services in other stacks. Planned, not created yet.
- **Tailscale and SSH stay on the host**, not in Docker.
- **Bind mounts need a leading `/` (or `./`).** `srv/data/x:/config` without it is read as a named volume and fails.

## Storage (current state)
The server's OS is on a 128 GB SSD; a 2 TB SSD is installed but not yet mounted. Compose files are drafted with the final paths (`/srv/media`, `/srv/data`) but nothing is deployed until the 2 TB disk is mounted at `/srv`. Reason: config, cache and databases grow large and do not belong on the small system disk.

## Immich, not Nextcloud
Immich is a photo/video library. Syncthing, FileBrowser and Samba already cover file sync and access, so Nextcloud would mostly duplicate them and add maintenance. Revisit only for calendar/contacts or collaborative document editing.
