# ops

Homepage (dashboard, written) and Home Assistant (planned, not written).

**Status:** Homepage written, not deployed yet.

## Homepage
- Reachable at `http://omarchy-tower:3002` (3000 is Grafana). Container port 3000 is mapped to 3002.
- Dashboard config lives in this repo under `homepage/` and is mounted at `/app/config`: `services.yaml` (links to every service), `settings.yaml` (title, theme, layout) and `widgets.yaml` (CPU, memory, clock). No secrets are in these files; widgets that need API keys are deliberately left out.
- `HOMEPAGE_ALLOWED_HOSTS` is required or Homepage rejects the request. It lists `omarchy-tower:3002` and `localhost:3002`; add the Tailscale IP or FQDN if you open it that way.
- Runs as your user (`PUID`/`PGID`), so `./homepage` must belong to you. Runtime logs go to `homepage/logs/` (git-ignored).
- Docker socket is not mounted (it would give the container control of Docker); add it later only if you want container status on the dashboard.

## Home Assistant
On the plan, **not being implemented now**. When it is, it likely needs host networking for device discovery; decide that then.

## Setup on the server
```
cp .env.example .env              # PUID/PGID
docker compose config
docker compose up -d
```
