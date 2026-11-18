# Home server: service choices

Hardware: laptop, i5 11th gen, 32 GB RAM, 2 TB SSD, RTX 3050 Ti Mobile (4 GB VRAM). WiFi only (no ethernet).
OS: Omarchy (Arch-based, Hyprland).
Runtime: Docker + Docker Compose for everything that can run in a container.
Access: SSH with keys only, reached over Tailscale (`ssh omarchy-tower`). No router access, so nothing is forwarded to the internet. From outside the home, everything is reachable only through Tailscale; on the home LAN the services are also reachable directly by IP and port (no firewall).

Status: SSH and Tailscale are done; the Docker Compose stacks are written and waiting to be deployed. See `roadmap.md`.

## Media
- Jellyfin: movies and TV (NVENC transcoding)
- Arr stack: Sonarr, Radarr, Prowlarr, Bazarr. No adult-content arrs (Whisparr), no Tdarr.
- qBittorrent (no VPN for now; Gluetun is in the compose file, commented out)
- Seerr: requests (successor to Jellyseerr)
- Audiobookshelf: audiobooks and podcasts
- Ebooks: Calibre-Web-Automated (OPDS, Kindle/KOReader sync, watch-folder import). Books are added manually or through its book downloader. Booklore is a newer option, not yet evaluated.

## Files and docs
- Nextcloud: files, notes, calendar, contacts, tasks (official image + Compose, plain HTTP)
- Immich: photos and videos
- Dropped: Samba, FileBrowser, FreshRSS, Syncthing

## Ops (minimal)
- Homepage: dashboard
- Uptime Kuma (in the `network` stack)
- Home Assistant (planned, not implemented now)

## Access and networking
- SSH: key-only. In `sshd_config`: `PasswordAuthentication no`, `KbdInteractiveAuthentication no`, `PermitRootLogin no`, `AllowUsers <user>`. Keep the private key on the laptop, protected by a passphrase and ssh-agent.
- No direct SSH from the internet: there is no router access, so there is no port forward. SSH is reached over Tailscale only.
- Tailscale: how every service is reached from outside the home. Nothing is forwarded on the router.

## Remote development (the server is the dev machine)
Goal: work on the server most of the time. The laptop is a terminal.

- Connect with `ssh omarchy-tower`, then `tmux` and Claude Code. Sessions survive disconnects.

### Dotfiles
- chezmoi: dotfiles live in a **separate repository** (not this one), applied to the laptop and the server and into dev containers. Version only config you changed on purpose, so Omarchy updates do not conflict.

### Dev containers
- The standard is the Dev Container spec (`devcontainer.json`, containers.dev), supported by VS Code Dev Containers, GitHub Codespaces and the reference `devcontainer` CLI.
- Chosen implementation: `devcontainer.json` + the `devcontainer` CLI on the server (headless, scriptable, runs on Docker). DevPod is unmaintained, so avoid it.
- One dev container per project holds that project's toolchain. It also acts as the agent sandbox (see below).


## Cloud agents
Goal: offload work to the server, close the laptop, collect results later.

- Run Claude Code in tmux on the server over SSH. Detach, close the laptop, reattach later with `tmux attach`.
- Handoff from laptop to server: commit to a WIP branch, push, write `HANDOFF.md`, start a new session on the server.

### Agent isolation
- Run agents inside the project's dev container (Docker), not on the host.
- Mount only the repo. Do not mount media or `.env` files with other secrets.
- Use a scoped GitHub token (push to branches, no admin). The agent pushes a branch, and the result is reviewed as a PR.
- Avoid skipping permission prompts on the host. Unattended runs belong in the container.

## Container tooling: when to use which
| Tool | Role here | Use it for |
|---|---|---|
| Docker + Compose | Runtime for all services | Jellyfin, arr stack, Immich, etc. |
| Dev containers | Dev environments on top of Docker | Per-project toolchains and agent sandboxes. A spec, not a runtime. |

Rule: Docker for services, dev containers for projects.


## Decisions
- Ebooks: Calibre-Web-Automated for a novel/ebook library.
- OS: Omarchy.
- SSH: key-only, reached over Tailscale. Everything else behind Tailscale.
- Services run on Docker where possible.
- Dev: the server is the main dev machine, reached over SSH (tmux), with dev containers per project.
- Cloud agents: Claude Code in tmux.

## Future / not now
- Cloud gaming: Sunshine + Moonlight over Tailscale. Not part of this run.
- Paperless-ngx: not worth investing in now.

## Notes and risks
- Omarchy is a rolling-release Arch system. Updates can break things, so update deliberately.
- qBittorrent runs without a VPN for now (Gluetun is commented out). Peers see the home IP and the ISP can see the traffic. Accepted risk; mitigations: speed limits (WiFi only), a strong WebUI password, WebUI not exposed to the internet (no port forward; reachable from the home LAN and Tailscale). Enabling the VPN later is documented in `compose/media/compose.yaml`.
