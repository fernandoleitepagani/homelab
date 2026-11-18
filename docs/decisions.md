# Decisions

See `server-plan.md` for the full rationale.

## Settled
- Server: gaming laptop, i5 11th gen, 32 GB RAM, RTX 3050 Ti (4 GB), WiFi only. OS on a 128 GB SSD; a 2 TB SSD is formatted and mounted at `/srv`.
- OS: Omarchy. Update deliberately; it is rolling release.
- Dotfiles: a separate repo managed with chezmoi, not tracked here. Dev container templates, shell functions and in-container setup live there (see `devcontainers-plan.md`).
- Remote access: SSH (keys only) plus Tailscale. CGNAT checked; Tailscale works on the college WiFi, so no fallback is needed for now.
- Docker `data-root` moves to `/srv/docker` on the 2 TB disk (`host/docker/`).
- Compose: one `compose.yaml` per stack, written by hand. Layout and reasons in `compose/README.md`.
- Implementation order: Immich first, then the rest.
- Dropped: Caddy, Samba, FileBrowser, FreshRSS (no replacements for now), Lidarr, Navidrome (no music), NZBGet (no usenet).
- Added: Uptime Kuma (in `network`, written), Homepage (in `ops`, written), Home Assistant (in `ops`; planned, not implemented now).
- Updates are manual (`automation/scripts/update-stacks.sh`, `runbooks/update-stacks.md`); Omarchy updates are out of scope there.
- Runbooks written; `runbooks/server-prep.md` is a living checklist and log.
- VPN: Gluetun stays commented out for now; qBittorrent runs without a VPN.
- All images use `latest` (Immich's Redis and Postgres are digest-pinned as upstream requires).
- Nextcloud for files, notes, calendar, contacts and tasks, installed with the official image + Compose over plain HTTP (All-in-One rejected: it requires a domain and HTTPS). Immich stays the photo app.
- Paths written directly in compose files; only secrets go in untracked `.env` files.
- No custom hostname; the MagicDNS name `omarchy-tower` is enough.

## Risks accepted
- qBittorrent runs without a VPN (Gluetun commented out): peers and the ISP can see the home IP. Mitigations: speed limits, a strong WebUI password, no port forwarding (reachable only from the home LAN and Tailscale).
- Image tags are `latest`, so updates are manual and can break things (see roadmap).

## Open
- AI-memory server: dealt with later (needs a spec).
- Home Assistant: planned in `ops`, not implemented now.
- VPN provider, when the VPN is enabled.

## 2026-11-18, first deployment
- Docker's containerd image store keeps image layers in `/var/lib/containerd`, which `data-root` does not move; it filled the 128 GB OS disk. containerd's `root` is now `/srv/containerd` (`host/docker/README.md`).
- Omarchy's `ufw` is active; web ports are opened for the `tailscale0` interface only. LAN access is optional and documented in `host/README.md`.
- Sonarr/Radarr import by hardlink from `/data/torrents`; qBittorrent never writes into the libraries.
