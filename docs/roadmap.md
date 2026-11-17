# Roadmap

- [x] SSH hardened (keys only, no root, AllowUsers)
- [x] Tailscale on server, client, phone; MagicDNS alias `omarchy-tower`; works on campus WiFi
- [x] Server stays awake with lid closed
- [x] 2 TB disk formatted and mounted at `/srv`
- [ ] Move Docker `data-root` to `/srv/docker` (`host/docker/`)
- [ ] NVIDIA container toolkit
- [ ] Create host folders under `/srv/data` and `/srv/media`
- [ ] 1. Immich (`compose/files/immich`) written, deploy
- [ ] 2. Pi-hole (`compose/network`) written, deploy; set as tailnet nameserver
- [ ] Jellyfin, media stack (arr + qBittorrent), books: written, deploy
- [ ] Syncthing, Samba, Grafana, Uptime Kuma, Homepage, Home Assistant: write
- [ ] Backups: restic laptop -> server (`backup/restic`); protect `/srv/media`, `/srv/data/immich`
- [ ] Automation, Ansible, dev containers, lab (later)
