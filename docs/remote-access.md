# Remote access: SSH + Tailscale

## SSH (done)
- sshd enabled; host keys generated with `sudo ssh-keygen -A`.
- Hardening drop-in: `host/ssh/sshd_config.d/10-hardening.conf` (keys only, no root, AllowUsers).
- Check: `sudo sshd -T | grep -Ei 'passwordauthentication|kbdinteractive|permitrootlogin|allowusers'`
- Client alias `omarchy-tower` (HostName = Tailscale name): see `host/ssh/client-config.example`.
- Always test a new login from a second terminal before closing the working one.

## Server stays awake
- `host/power/logind-lid.conf` installed to `/etc/systemd/logind.conf.d/10-lid.conf`; apply with `sudo systemctl kill -s HUP systemd-logind` (no logind restart, it can drop the desktop session).
- Omarchy has no hypridle; idle is in the Omarchy shell (`idle.lock`/`idle.screensaver` in `~/.config/omarchy/shell.json`, screen lock/screensaver only, no suspend). Run `omarchy toggle idle stay-awake` and check `omarchy toggle idle status`; recheck after reboot.
- Verified: lid closed, `ssh omarchy-tower` still works.

## Stable address
- No router access, so no DHCP reservation. Tailscale's name/IP replaces the LAN IP for remote use.

## Tailscale (done)
1. `sudo pacman -S --needed tailscale && sudo systemctl enable --now tailscaled && sudo tailscale up`
2. Disable key expiry for the server in the admin console.
3. Installed on client and phone; alias `omarchy-tower` uses the MagicDNS name `omarchy-tower`.
4. Campus test done: Tailscale works on the college WiFi.

## If Tailscale is ever blocked on campus (not needed so far)
DERP over 443 usually works. Fallbacks, in order: phone hotspot, own DERP relay on a VPS, sshd on 443 or reverse tunnel to a VPS.

## Key expiry
Tailscale device keys expire (the default is about 180 days) and an expired device drops off the tailnet until it re-authenticates. Disable it per device, in the admin console: https://login.tailscale.com/admin/machines > the device's `...` menu > **Disable key expiry**. Do it for the server (done), the laptop and the phone. It cannot be changed from the command line.
