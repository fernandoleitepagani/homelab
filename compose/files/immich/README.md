# files/immich

Immich: photo and video library (phone auto-upload, face/object search, albums, maps). Nextcloud runs alongside it for everything except photos (see `../../README.md`).

**Status:** written (implementation order 1). Not deployed yet.

## What the file does
Based on the official compose file, with these changes: paths written directly, `restart: unless-stopped`, comments, no `extends`.
| Service | Role |
|---|---|
| `immich-server` | Web UI and API on port **2283** |
| `immich-machine-learning` | Face recognition, smart search. CPU image |
| `redis` (Valkey) | Job queue and cache |
| `database` | Postgres with the VectorChord extension (pinned by digest) |

## Paths
| Host | Container | Notes |
|---|---|---|
| `/srv/data/immich/library` | server `/data` | The photo library. **Back this up** |
| `/srv/data/immich/postgres` | database | Must be a local SSD, not a network share |
| `/srv/data/immich/model-cache` | ML `/cache` | Downloaded ML models |

## Choices and reasons
- **Machine learning on the CPU:** the RTX 3050 Ti has 4 GB VRAM, shared with Jellyfin's transcoding. For GPU use, switch the ML image tag to `${IMMICH_VERSION:-release}-cuda` and add the NVIDIA device settings; try it only if CPU is too slow.
- **`IMMICH_VERSION=release`:** latest stable (user choice). Immich moves fast and sometimes has breaking changes, so read release notes before `docker compose pull`. Pin a version in `.env` to freeze it.
- **DB password in `.env`:** secret, git-ignored.
- **Immich is not a backup**: deleting a photo in Immich deletes the file.

## Setup on the server
```
mkdir -p /srv/data/immich/{library,postgres,model-cache}
cp .env.example .env              # then set DB_PASSWORD (openssl rand -hex 16)
docker compose config
docker compose up -d
docker compose logs -f immich-server
```
Open `http://omarchy-tower:2283`, create the admin account, then connect the phone app using the same URL (the phone must be on the tailnet).
