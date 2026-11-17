# network

Pi-hole now; Grafana and Uptime Kuma planned. Caddy was dropped. All access is over Tailscale.

**Status:** Pi-hole written (implementation order 2). Not deployed yet.

## Pi-hole
DNS server with ad/tracker blocking, web UI on `http://omarchy-tower:8081/admin`.
- Port **53** (TCP/UDP) for DNS, `8081` for the web UI (80 is left free).
- Data in `/srv/data/pihole`. Web password `PIHOLE_PASSWORD` in `.env` (git-ignored).
- `FTLCONF_dns_listeningMode=all` is required when Pi-hole runs in a bridge network. Upstream resolvers are 1.1.1.1 and 9.9.9.9 (change with `FTLCONF_dns_upstreams`).

### Limits and how to use it
- **No router access, so Pi-hole cannot be the network's DNS for the whole home.** It serves devices on the tailnet only.
- To use it: Tailscale admin console > DNS > Nameservers > add the server's Tailscale IP (`tailscale ip -4`) and turn on "Override DNS servers". Tailscale devices then use Pi-hole for DNS, at home and away.
- **The server itself should not depend on Pi-hole for DNS** (it would break its own boot and `docker pull` if the container is down). Leave the host's resolver as is.
- With no firewall, port 53 is reachable from the home LAN too. Pi-hole answers all interfaces; do not forward port 53 on any router.

### Port 53 conflict
`systemd-resolved` may already listen on port 53, which makes `docker compose up` fail with "address already in use". Check with `sudo ss -lntup | grep ':53 '`. If it is taken, disable the stub listener: create `/etc/systemd/resolved.conf.d/10-no-stub.conf` with `[Resolve]` and `DNSStubListener=no`, then `sudo systemctl restart systemd-resolved`.

## Planned (not written)
- **Grafana:** dashboards. Needs a data source (Prometheus is planned for the Kubernetes phase); decide that before deploying it.
- **Uptime Kuma:** up/down monitoring of the other services.

## Setup on the server
```
mkdir -p /srv/data/pihole
cp .env.example .env              # then set PIHOLE_PASSWORD
docker compose config
docker compose up -d
```
