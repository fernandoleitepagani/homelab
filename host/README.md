# host

Host setup files: SSH hardening (`ssh/`), power settings so the server stays awake (`power/`), Docker's `daemon.json` with the data-root move, log rotation and NVIDIA runtime (`docker/`), and the Sunshine/Moonlight setup (`streaming/`).

## Firewall (Omarchy ships `ufw`, active, deny incoming)
Only SSH and a few ports are open by default, so the web apps time out until rules exist. Applied on the server:
```
sudo ufw allow in on tailscale0      # Tailscale only; if still blocked: sudo ufw route allow in on tailscale0
# optional LAN access (home network only, not campus WiFi):
SUBNET=$(ip -4 route | awk '/proto kernel/ && !/tailscale|docker|br-/ {print $1; exit}')
sudo ufw allow from $SUBNET && sudo ufw route allow from $SUBNET
```
Homepage also needs the address you browse to in `HOMEPAGE_ALLOWED_HOSTS` (`compose/ops/compose.yaml`).
