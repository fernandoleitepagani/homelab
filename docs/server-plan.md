# Home server: service choices

Hardware: laptop, i5 11th gen, 32 GB RAM, 2 TB SSD, RTX 3050 Ti Mobile (4 GB VRAM). WiFi only (no ethernet).
OS: Omarchy (Arch-based, Hyprland).
Runtime: Docker + Docker Compose for everything that can run in a container.
Access: SSH with keys only (direct). Everything else is reachable only through Tailscale.

Status: decisions below. Next step is the Docker Compose layout.

## Media
- Jellyfin: movies and TV (NVENC transcoding)
- Arr stack: Sonarr, Radarr, Lidarr, Prowlarr, Bazarr. No adult-content arrs (Whisparr), no Tdarr.
- qBittorrent (run it behind a VPN container such as Gluetun)
- Jellyseerr: requests
- Audiobookshelf: audiobooks and podcasts
- Music: Navidrome (not Jellyfin), see decision below
- Ebooks: Calibre-Web-Automated (OPDS, Kindle/KOReader sync, watch-folder import). Books are added manually or through its book downloader. Booklore is a newer option, not yet evaluated.

## Files and docs
- Syncthing
- FileBrowser
- Samba
- FreshRSS
- Immich

## Backup
- Restic: backs up the laptop to a repository on the server over SFTP (via SSH). Encrypted, deduplicated, snapshots. Scheduled with a systemd timer on the laptop (Backrest or resticprofile are optional helpers).
- Future implementation: back up the server's own data to a cloud target (e.g. Backblaze B2). Restic can write to B2/S3 directly, so Rclone is probably not needed. Not part of this run.

## DNS
- Pi-hole

## Ops (minimal)
- VM desktops for openbot/grokbot/hermes
- Homepage: dashboard

## Access and networking
- SSH: key-only. In `sshd_config`: `PasswordAuthentication no`, `KbdInteractiveAuthentication no`, `PermitRootLogin no`, `AllowUsers <user>`. Keep the private key on the laptop, protected by a passphrase and ssh-agent.
- Direct SSH needs: a router port forward, a stable way to find the home IP (dynamic DNS), and an ISP that does not use CGNAT. Check the CGNAT point first.
- Tailscale: all other services (Jellyfin, Pi-hole, Caddy sites, etc.). Nothing else is forwarded on the router.

## Remote development (the server is the dev machine)
Goal: work on the server most of the time. The laptop is a terminal.

- Connect with `ssh server`, then `tmux`, then editor (Neovim/Helix) and Claude Code. Sessions survive disconnects.
- VS Code Remote-SSH from the laptop is an option: editor on the laptop, files, terminals and builds on the server.

### Dev containers
- The standard is the Dev Container spec (`devcontainer.json`, containers.dev), supported by VS Code Dev Containers, GitHub Codespaces and the reference `devcontainer` CLI.
- Chosen implementation: `devcontainer.json` + the `devcontainer` CLI on the server (headless, scriptable, runs on Docker), and VS Code Dev Containers over Remote-SSH when using VS Code. DevPod is unmaintained, so avoid it.
- One dev container per project holds that project's toolchain. It also acts as the agent sandbox (see below).

### Dotfiles and tools
- chezmoi: dotfiles in a git repo, applied to the laptop and the server. Version only config you changed on purpose, so Omarchy updates do not conflict.
- mise: pinned tool versions per repo (`mise.toml`: node, python, terraform, kubectl, helm...). Also used in CI.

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
| Docker + Compose | Runtime for all services | Jellyfin, arr stack, Pi-hole, Caddy, Immich, etc. |
| Dev containers | Dev environments on top of Docker | Per-project toolchains and agent sandboxes. A spec, not a runtime. |
| Podman | Phase 1 learning only | Rootless, daemonless, Quadlet/systemd, `podman generate kube`. Not used for the main stack. |

Rule: Docker for services, dev containers for projects, Podman for Phase 1 learning.

## DevOps lab
- VMs: KVM through libvirt (`virt-manager`) on Omarchy, using a NAT network (works over WiFi). Keep VMs small (about 2 GB RAM per k3s node), so 2 to 3 nodes fit.
- Terraform/OpenTofu uses the libvirt provider.
- Proxmox is not used: it replaces the host OS, and its bridged networking works badly over WiFi.

## Learning plan: DevOps
Goal: use the server to learn containers, Kubernetes, CI/CD and IaC for the job market. Each phase should produce a portfolio repo.

### Phase 1: Containers (2-3 weeks)
- Dockerfiles for a small app in 2 languages: multi-stage builds, layer caching, non-root user, `.dockerignore`, alpine vs distroless. Check image size and scan with `trivy`.
- Compose: app + Postgres + Redis + reverse proxy with healthchecks, `depends_on` conditions, named volumes, networks, secrets, profiles.
- Dev containers: write a `devcontainer.json` for the app.
- Podman: run the same stack rootless. Learn the differences (daemonless, pods, `podman generate kube`, Quadlet/systemd units).
- Interview topics: namespaces and cgroups, image layers, CMD vs ENTRYPOINT, container networking.

### Phase 2: Infrastructure as Code (3 weeks)
- Ansible: roles to harden the host (SSH, firewall, users), install Docker, deploy the Compose stacks. Must be idempotent; goal is to rebuild the server from nothing.
- Terraform/OpenTofu: provision libvirt VMs and DNS records. Learn state, modules, variables, `plan`/`apply`.
- Keep everything in Git with a clean structure and a README.

### Phase 3: CI/CD (2-3 weeks)
- GitHub Actions on a public repo (employers see it).
- Pipeline: lint, test, build image, scan, push to a registry, deploy. Add caching, matrix builds, environment approvals.
- IaC pipeline: Terraform/Ansible `plan` on PR, `apply` on merge.

### Phase 4: Kubernetes (6-8 weeks, the biggest part)
- k3s on 2-3 libvirt VMs from Phase 2 for a multi-node cluster.
- Order: Pods/Deployments/Services, ConfigMaps/Secrets, Ingress (Traefik) + cert-manager, PersistentVolumes, probes and resource limits, HPA, RBAC, NetworkPolicies, Helm and Kustomize, GitOps with Argo CD or Flux.
- Practice troubleshooting (`kubectl describe`, logs, events) and break things on purpose.
- Add Prometheus + Grafana to the cluster.

### Phase 5: Capstone
One repo that combines everything: a push triggers CI, which builds and scans an image and updates a manifest. Argo CD deploys it to a k3s cluster built by Terraform and Ansible. Add monitoring and a written runbook. This is the main interview material.

### Job-market tips
- Certifications: CKA is the most valued (practice on your own cluster); Terraform Associate is cheap and quick.
- Public repos: clean commit history, READMEs that explain the "why".
- Keep practicing Linux, networking (DNS, TCP, TLS) and Git; they come up in every interview.
- Redo part of the capstone on one cloud's free tier (AWS/GCP/Azure).
- Run experiments in VMs, not on the production services above.

## Decisions
- Music: Navidrome over Jellyfin. It is built for music (gapless, scrobbling, playlists, smart libraries) and works with many Subsonic clients (Symfonium, Feishin, DSub). Jellyfin's music support is basic.
- Ebooks: Calibre-Web-Automated for a novel/ebook library.
- OS: Omarchy.
- Backup: restic from the laptop to the server over SFTP. Server data to the cloud is a future implementation.
- SSH: direct, key-only. Everything else behind Tailscale.
- Services run on Docker where possible.
- Dev: the server is the main dev machine, reached over SSH (tmux), with dev containers per project.
- Cloud agents: Claude Code in tmux.

## Future / not now
- Cloud gaming: Sunshine + Moonlight over Tailscale. Not part of this run.
- Offsite backup of the server's own data to a cloud target (restic to B2/S3). Not part of this run.
- Paperless-ngx and Home Assistant: not worth investing in now.

## Notes and risks
- Syncthing is sync, not backup. It replicates deletions.
- Omarchy is a rolling-release Arch system. Updates can break things, so update deliberately.
