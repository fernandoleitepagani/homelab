# network

Grafana (dashboards) and Uptime Kuma (monitoring). Caddy was dropped. All access is over Tailscale.

**Status:** both written. Not deployed yet.

| Service | Port | URL | Data |
|---|---|---|---|
| Grafana | 3000 | `http://omarchy-tower:3000` | `/srv/data/grafana` |
| Uptime Kuma | 3001 | `http://omarchy-tower:3001` | `/srv/data/uptime-kuma` |

## Grafana
Dashboards. Starts with **no data source**: add one in the UI (e.g. Prometheus) before it shows anything. Runs as your user (`PUID`/`PGID`), so `/srv/data/grafana` must belong to you. `GRAFANA_PASSWORD` sets the first-run admin password only.

## Uptime Kuma
Monitors whether the other services respond. Create the admin account on first visit, then add monitors (HTTP checks such as `http://omarchy-tower:8096`). Uses the `:2` tag on purpose: `latest` currently points to an older major version and the project's README recommends `:2`. It is not given the Docker socket (not needed for HTTP checks).

## Setup on the server
```
mkdir -p /srv/data/{grafana,uptime-kuma}
cp .env.example .env              # set GRAFANA_PASSWORD, PUID/PGID
docker compose config
docker compose up -d
```
