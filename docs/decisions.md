# Decisions

See `server-plan.md` for the full rationale.

## Settled
- Server: gaming laptop, i5 11th gen, 32 GB RAM, RTX 3050 Ti (4 GB), WiFi only. OS on a 128 GB SSD; a 2 TB SSD is formatted and mounted at `/srv`.
- OS: Omarchy. Update deliberately; it is rolling release.
- Dotfiles: separate repo, not tracked here.
- Remote access: SSH (keys only) plus Tailscale. CGNAT checked; Tailscale works on the college WiFi, so no fallback is needed for now.
- Docker `data-root` moves to `/srv/docker` on the 2 TB disk (`host/docker/`).
- Compose: one `compose.yaml` per stack, written by hand. Layout and reasons in `compose/README.md`.
- Implementation order: 1 Immich, 2 Pi-hole, then the rest.
- Dropped: Caddy, FileBrowser, FreshRSS (the last two to be replaced, TBD), Lidarr, Navidrome (no music), NZBGet (no usenet).
- Added: Grafana and Uptime Kuma (in `network`), Home Assistant (in `ops`; planned, not implemented now).
- VPN: Gluetun stays commented out for now; qBittorrent runs without a VPN.
- All images use `latest` (Immich's Redis and Postgres are digest-pinned as upstream requires).
- Immich for photos; Nextcloud not used.
- Paths written directly in compose files; only secrets go in untracked `.env` files.
- No custom hostname; the MagicDNS name `omarchy-tower` is enough.

## Open
- AI-memory server: dealt with later (needs a spec).
- Replacements for FileBrowser and FreshRSS.
- Grafana data source (Prometheus?) before deploying Grafana.
- VPN provider, when the VPN is enabled.
