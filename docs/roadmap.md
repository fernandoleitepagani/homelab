# Roadmap

See `runbooks/server-prep.md` for the living checklist and log of what is actually done on the server.

- [x] SSH hardened (keys only, no root, AllowUsers)
- [x] Tailscale on server, client, phone; MagicDNS alias `omarchy-tower`; works on campus WiFi
- [x] Server stays awake with lid closed
- [x] 2 TB disk formatted and mounted at `/srv`
- [x] Compose files written: Immich, Nextcloud, Uptime Kuma, Jellyfin, media (arr + qBittorrent), books, Homepage
- [x] Runbooks written (server prep, update, recover SSH, rebuild); update script and Makefile
- [x] Stub created: devcontainers
- [ ] Server prep (not done yet): Docker data-root, NVIDIA toolkit, folders, `.env` files, clone the repo
- [ ] Deploy in order: Immich first, then Nextcloud, Jellyfin, media, books, Uptime Kuma, Homepage
- [ ] Configure the apps after first start
- [ ] Tailscale: disable key expiry on the laptop and phone
- [ ] Dev containers: follow `docs/devcontainers-plan.md`
- [ ] Later: Home Assistant, AI-memory server, VPN for qBittorrent
