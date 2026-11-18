# media

Media stacks, one folder each:
- `jellyfin/`: Jellyfin (own file; GPU, must not restart with the arr apps)
- `compose.yaml`: qBittorrent, Prowlarr, Sonarr, Radarr, Bazarr, Seerr (Gluetun is in the file, commented out)
- `books/`: Audiobookshelf, Calibre-Web-Automated

See `../README.md` for the reasons behind the grouping.

## Setup notes (learned on first run)
- **Containers reach each other by name**, never `localhost`: Sonarr/Radarr use `qbittorrent:8080`, Prowlarr uses `sonarr:8989` / `radarr:7878`, Bazarr and Seerr use the same names. Jellyfin is in another stack: use the server's address.
- **qBittorrent default save path must be `/data/torrents`.** The image default `/downloads` is not mounted, so every torrent ends "Errored" (`file_open failed`). Also check that categories do not override it.
- **Flow:** qBittorrent downloads to `/data/torrents`; Sonarr/Radarr import (hardlink, no extra disk) into `/data/tv_shows` and `/data/movies`; Jellyfin reads those. Deleting a title in Jellyfin leaves the torrent copy until it is removed in qBittorrent.
- **Fake releases exist.** A release whose files end in `.exe` is malware. Block `*.exe *.scr *.bat *.msi` in qBittorrent (Options > Downloads > Excluded file names) and blocklist the release from Sonarr/Radarr's queue.
- **Prowlarr** asks for authentication on first run. Use Forms with "Enabled" (not "Disabled for Local Addresses") and leave Allowed Hosts empty.
- **Indexers:** public indexers come and go; keep the ones that pass Test. Blocked ones are DNS or ISP blocks (try `"dns": ["1.1.1.1","8.8.8.8"]` in `daemon.json`), Cloudflare (needs FlareSolverr) or IP blocks (needs the VPN).
- **Firewall:** Omarchy's `ufw` blocks the web ports until `ufw allow in on tailscale0` is set (see `host/README.md`).
