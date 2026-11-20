# Later plans: Home Assistant, AI memory, cloud gaming

None of these is deployed. Each section says what it is, how it would fit this server, what to decide first and the risks. Facts about third-party projects come from their own pages and general knowledge; verify versions, image names and variables before writing compose files, as in `compose/README.md`.

## 1. Home Assistant (stack: `compose/ops/homeassistant`, written)
**What:** home automation hub: integrates smart devices (lights, plugs, sensors, TVs, phones) and runs automations.

**Install method:** the **Container** install, `ghcr.io/home-assistant/home-assistant:stable`. It has no Supervisor, so no one-click add-ons (anything else runs as a normal service in this repo, which is fine). Config in `/srv/data/homeassistant:/config`, web UI on port 8123.

**Fit and constraints**
- Device discovery (mDNS, SSDP) needs the container on the host network: `network_mode: host`. Then `ports:` is ignored and Docker does not publish anything; the port rule for Tailscale (`ufw allow in on tailscale0`) already covers 8123.
- The server is on WiFi without router access. Cloud-based devices (Tuya, Google, Alexa) work; local discovery works on whatever network the laptop is on, which on campus WiFi will not see your devices. Decide where the server lives before relying on local devices.
- USB dongles (Zigbee/Z-Wave) need `devices:` passthrough (`/dev/serial/by-id/...`). Skip unless you buy one.
- Phone app access: over Tailscale, `http://omarchy-tower:8123`. The companion app accepts HTTP; some features (location sharing) work better with HTTPS. Not needed now.
- Add it to Homepage (`compose/ops/homepage/services.yaml`) and Uptime Kuma when deployed.

**Decide first:** which devices you actually want to control, and where the server will live. Without devices there is little to automate.

**Status:** compose file written (`compose/ops/homeassistant/`) and in the update script. **Steps when ready:** see its README (`mkdir /srv/data/homeassistant`, `.env`, `docker compose up -d`, open `:8123`, create the owner account, add integrations). Backup: copy `/srv/data/homeassistant` (it is small).

## 2. AI memory server (stack: `compose/ai-memory`)
**What:** [akitaonrails/ai-memory](https://github.com/akitaonrails/ai-memory) (MIT). Long-term memory for AI coding agents: one Rust binary runs an MCP/HTTP server that owns a data directory (git-versioned markdown wiki as source of truth, raw transcripts, SQLite with full-text search and optional embeddings). Agents (Claude Code and many others) connect over MCP or the HTTP API and use hooks to capture sessions and fetch a brief at session start. This replaces the earlier "needs a spec" item.

**Install method:** Docker image `akitaonrails/ai-memory` (amd64/arm64). Its quick start runs one container with port **49374** bound to `127.0.0.1` and a volume at `/data`. No external database; no GPU requirement stated. Embedding models are optional (hosted providers or local models); search works without API keys.

**Fit and constraints**
- Single small service: `ports: 49374:49374`, volume `/srv/data/ai-memory:/data`.
- **Authentication:** the page says the Docker quick start has **no authentication** and the server binds to loopback by default; native installs get a bearer token. Exposing it on the server's network (Tailscale or LAN) means it must have a token (or user accounts/OIDC) configured. Find the exact setting in the project's docs before writing the file; do not publish the port without auth.
- Clients: Claude Code on the laptop connects over Tailscale (`http://omarchy-tower:49374`) through MCP registration and `install-hooks` (per the project's docs). Use the same server from every machine so context follows you.
- It stores session transcripts: treat the data directory as sensitive, keep it out of the repo, and include it in backups (the wiki is a git repo, SQLite is a single file).
- Maintenance: active repository (frequent commits, changelog, upgrade guides for 2.x to 3.0). Pin the image tag instead of `latest` here, since major upgrades have migration steps.

**Decide first:** which agents will use it; whether embeddings (and which provider, cost) or keyword search only; token vs per-user accounts.

**Steps when ready:** read the project's Docker and auth docs; write `compose/ai-memory/{compose.yaml,.env.example,README.md}` (token in `.env`); `mkdir /srv/data/ai-memory`; start; register the MCP server and hooks on the laptop; test a handoff; add to Homepage, Uptime Kuma and backups.

## 3. Cloud gaming: Sunshine + Moonlight (`future/gaming`)
**What:** Sunshine (host) streams the desktop or a game using the NVIDIA hardware encoder; Moonlight (client on phone, laptop, TV) plays it.

**Install method:** **not Docker.** Sunshine runs on the host (Arch package/AUR or Flatpak) because it needs the GPU, input devices and the desktop session. Games run through Steam (Proton) on the same host.

**Fit and constraints**
- **Hardware:** RTX 3050 Ti Mobile with 4 GB VRAM: fine for 1080p60 of lighter or older games, tight for modern titles. NVENC handles encoding with little CPU load, but the GPU is shared with Jellyfin transcoding (do not do both at once).
- **Network (the real limit):** the server is on WiFi. Moonlight wants low, steady latency; WiFi jitter shows as stutter. Over Tailscale the stream must be a **direct** connection; if Tailscale falls back to a relay (DERP), latency is too high. Check with `tailscale status` / `tailscale ping`. Campus WiFi that blocks UDP would break it.
- **Ports** (verify in Sunshine's docs): TCP 47984, 47989, 47990 (web UI), 48010 and UDP 47998-48000. Allow them on `tailscale0` only (already covered by the existing rule).
- **Display:** Omarchy runs Hyprland (Wayland). Sunshine needs a session to capture (KMS capture on Wayland works but needs capabilities) and either the laptop screen on or a virtual display. The lid is configured to be ignored (`host/power/logind-lid.conf`), so test capture with the lid closed.
- **Power and heat:** a gaming load on a laptop used as a 24/7 server raises temperatures. Watch with `nvidia-smi` and `sensors`; consider a power limit.
- **Storage:** game library on `/srv/games` (the 2 TB drive), not the OS disk.

**Decide first:** is this worth it on WiFi? Test a Moonlight session at home over Tailscale with a light game before installing Steam libraries.

**Steps when ready:** install Sunshine and Steam on the host; pair Moonlight through Sunshine's web UI (`https://omarchy-tower:47990`); test latency; write the install steps and a systemd user service into `future/gaming/README.md` and promote it to `host/gaming/`.

## Order suggested
1. Backups (not in this document, but more important than all three).
2. AI memory (small, immediately useful for your workflow).
3. Home Assistant, only once you have devices to control.
4. Cloud gaming last, after testing the network.
