# Decisions

See `server-plan.md` for the full rationale.

## Settled
- Server: gaming laptop, i5 11th gen, 32 GB RAM, RTX 3050 Ti (4 GB), 2 TB SSD, WiFi only.
- OS: Omarchy (already installed). Update deliberately; it is rolling release.
- Dotfiles: separate repo, not tracked here.

- Compose: one `compose.yaml` per stack, written by hand (learning goal). Layout and reasons in `compose/README.md`.
- Jellyfin is its own stack, separate from the arr/download stack.
- Immich for photos; Nextcloud not used (overlaps Syncthing, FileBrowser, Samba).
- Paths written directly in compose files; only secrets go in untracked env files.
- No custom hostname for now; the MagicDNS name `omarchy-tower` is enough.
- Storage: OS on a 128 GB SSD, 2 TB SSD not yet mounted. Compose files are drafted on the laptop first; nothing deployed until `/srv` is on the 2 TB disk.

- No music: Lidarr and Navidrome dropped (reversed the earlier Navidrome decision in `server-plan.md`).

## Open
- Mount and format the 2 TB disk; decide whether to move Docker's `data-root` to it.
- VPN provider for Gluetun.
- AI-memory server: spec needed.
- CGNAT check (decides whether direct SSH with port forward works).
- Remote access from campus WiFi: Tailscale may be blocked. Fallbacks: DERP over 443, sshd on 443, VPS reverse tunnel, phone hotspot.
