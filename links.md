# Service links

All services run on `omarchy-tower` (Tailscale MagicDNS name) over plain HTTP. Start order and setup: `docs/runbooks/server-prep.md`.

| Service | Stack | URL |
|---|---|---|
| Homepage (dashboard) | `compose/ops` | http://omarchy-tower:3000 |
| Jellyfin | `compose/media/jellyfin` | http://omarchy-tower:8096 |
| Seerr | `compose/media` | http://omarchy-tower:5055 |
| Sonarr | `compose/media` | http://omarchy-tower:8989 |
| Radarr | `compose/media` | http://omarchy-tower:7878 |
| Prowlarr | `compose/media` | http://omarchy-tower:9696 |
| Bazarr | `compose/media` | http://omarchy-tower:6767 |
| qBittorrent | `compose/media` | http://omarchy-tower:8080 |
| Audiobookshelf | `compose/media/books` | http://omarchy-tower:13378 |
| Calibre-Web-Automated | `compose/media/books` | http://omarchy-tower:8083 |
| Nextcloud | `compose/files/nextcloud` | http://omarchy-tower:8082 |
| Immich | `compose/files/immich` | http://omarchy-tower:2283 |
| Uptime Kuma | `compose/network` | http://omarchy-tower:3001 |

Tailscale admin console: https://login.tailscale.com/admin/machines
