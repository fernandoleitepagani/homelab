# Roadmap

See `runbooks/server-prep.md` for the living checklist and log of what is actually done on the server.

- [x] SSH hardened (keys only, no root, AllowUsers)
- [x] Tailscale on server, client, phone; MagicDNS alias `omarchy-tower`; works on campus WiFi
- [x] Server stays awake with lid closed
- [x] 2 TB disk formatted and mounted at `/srv`
- [x] Compose files written: Immich, Nextcloud, Uptime Kuma, Jellyfin, media (arr + qBittorrent), books, Homepage
- [x] Runbooks written (server prep, update, recover SSH, rebuild); update script and Makefile
- [x] Server prep: Docker data-root, NVIDIA toolkit, folders, `.env` files, clone the repo
- [x] Deploy in order: Immich first, then Nextcloud, Jellyfin, media, books, Uptime Kuma, Homepage
- [x] Configure the apps after first start
- [x] Tailscale: disable key expiry on the laptop and phone
- [x] Cloud gaming / desktop streaming (Sunshine + Moonlight over Tailscale)
- [ ] Later: VPN for qBittorrent; backups
