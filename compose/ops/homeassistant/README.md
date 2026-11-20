# ops/homeassistant

Home Assistant (home automation hub). **Status:** written, not in use yet. It is in the update script, so the first `make update` or `update-stacks.sh` run starts it.

Reached at `http://omarchy-tower:8123` over Tailscale (or the server's LAN IP with the LAN firewall rule).

## Choices and reasons
- **Container install** (`ghcr.io/home-assistant/home-assistant:stable`): no Supervisor, so no one-click add-ons. Anything extra (Zigbee2MQTT, Mosquitto, ...) would be another service in this repo.
- **Own stack** under `ops/`, not in the Homepage file: it uses host networking and must be restarted independently.
- **`network_mode: host`**: discovery of devices on the LAN (mDNS, SSDP) does not work through Docker's bridge network. With host mode, `ports:` is ignored and the app listens on 8123 directly. The firewall rule `ufw allow in on tailscale0` already covers it (see `host/README.md`).
- **Not privileged.** USB dongles need a `devices:` line (commented in the file).
- **`stable` tag** is Home Assistant's own release channel. Back up `/srv/data/homeassistant` before updating: major releases can have breaking changes.
- Data in `/srv/data/homeassistant`. No secrets in the compose file; credentials are created in the web UI.

## Setup on the server
```
sudo mkdir -p /srv/data/homeassistant
cd compose/ops/homeassistant
cp .env.example .env              # TZ
docker compose config
docker compose up -d
docker compose logs -f homeassistant
```
Open `http://omarchy-tower:8123`; the first start takes a minute or two. Create the owner account and follow the onboarding.

## Notes
- Local device discovery only sees the network the server is on. On campus WiFi it will not see your home devices.
- Phone companion app: server URL `http://omarchy-tower:8123` over Tailscale.
- Add it to Homepage (`../homepage/services.yaml`) and Uptime Kuma when you start using it.
