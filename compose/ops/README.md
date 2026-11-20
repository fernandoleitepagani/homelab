# ops

Homepage (dashboard). Home Assistant has its own stack in `homeassistant/`.

**Status:** Homepage deployed.

## Homepage
- Reachable at `http://omarchy-tower:3000`.
- Dashboard config lives in this repo under `homepage/` and is mounted at `/app/config`: `services.yaml` (links to every service), `settings.yaml` (title, theme, layout) and `widgets.yaml` (CPU, memory, clock). No secrets are in these files; widgets that need API keys are deliberately left out.
- `HOMEPAGE_ALLOWED_HOSTS` is required or Homepage rejects the request. It lists `omarchy-tower:3000` and `localhost:3000`; add the Tailscale IP or FQDN if you open it that way.
- Runs as your user (`PUID`/`PGID`), so `./homepage` must belong to you. Runtime logs go to `homepage/logs/` (git-ignored).
- Docker socket is not mounted (it would give the container control of Docker); add it later only if you want container status on the dashboard.

## Home Assistant
Own stack in `homeassistant/` (host networking). Written, not in use yet; see its README.

## Setup on the server
```
cp .env.example .env              # PUID/PGID
docker compose config
docker compose up -d
```
