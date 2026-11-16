# Remote access: SSH + Tailscale

## SSH (done)
- sshd enabled; host keys generated with `sudo ssh-keygen -A`.
- Hardening drop-in: `host/ssh/sshd_config.d/10-hardening.conf` (keys only, no root, AllowUsers).
- Check: `sudo sshd -T | grep -Ei 'passwordauthentication|kbdinteractive|permitrootlogin|allowusers'`
- Client alias `omarchy-tower` (HostName = Tailscale name): see `host/ssh/client-config.example`.
- Always test a new login from a second terminal before closing the working one.

## Server stays awake
- `host/power/logind-lid.conf`, plus idle suspend disabled in Omarchy.

## Stable address
- No router access, so no DHCP reservation. Tailscale's name/IP replaces the LAN IP for remote use.

## Tailscale (done)
1. `sudo pacman -S --needed tailscale && sudo systemctl enable --now tailscaled && sudo tailscale up`
2. Disable key expiry for the server in the admin console.
3. Installed on client and phone; alias `omarchy-tower` uses the MagicDNS name `omarchy-tower`.
4. Campus test: `tailscale netcheck`, `tailscale status` (relay vs direct), `ssh server`.

## If Tailscale is blocked on campus
DERP over 443 usually works. Fallbacks, in order: phone hotspot, own DERP relay on a VPS, sshd on 443 or reverse tunnel to a VPS.
