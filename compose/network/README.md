# network

Uptime Kuma (monitoring). Caddy was dropped. All access is over Tailscale.

**Status:** written. Not deployed yet.

| Service | Port | URL | Data |
|---|---|---|---|
| Uptime Kuma | 3001 | `http://omarchy-tower:3001` | `/srv/data/uptime-kuma` |

## Uptime Kuma
Monitors whether the other services respond. Create the admin account on first visit, then add monitors (HTTP checks such as `http://omarchy-tower:8096`). Uses the `:2` tag on purpose: `latest` currently points to an older major version and the project's README recommends `:2`. It is not given the Docker socket (not needed for HTTP checks).

## Setup on the server
```
mkdir -p /srv/data/uptime-kuma
cp .env.example .env
docker compose config
docker compose up -d
```
