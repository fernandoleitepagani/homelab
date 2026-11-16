# Decisions

See `server-plan.md` for the full rationale.

## Settled
- Server: gaming laptop, i5 11th gen, 32 GB RAM, RTX 3050 Ti (4 GB), 2 TB SSD, WiFi only.
- OS: Omarchy (already installed). Update deliberately; it is rolling release.
- Dotfiles: separate repo, not tracked here.

## Open
- AI-memory server: spec needed.
- CGNAT check (decides whether direct SSH with port forward works).
- Remote access from campus WiFi: Tailscale may be blocked. Fallbacks: DERP over 443, sshd on 443, VPS reverse tunnel, phone hotspot.
