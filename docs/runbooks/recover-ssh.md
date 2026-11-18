# Runbook: cannot SSH into the server

Normal path: `ssh omarchy-tower` (key login over Tailscale). Work through these in order.

## 1. Is it the client?
- `tailscale status` on the client: is Tailscale connected and is `omarchy-tower` listed? If not, `sudo tailscale up`.
- `tailscale ping omarchy-tower`: does it answer? If yes, the network path is fine; skip to step 3.
- Try another network (phone hotspot).

## 2. Is the server reachable? (no ping answer)
- Is it powered on, awake and on WiFi? Check Uptime Kuma if it is reachable from elsewhere.
- **Needs physical access:** on the server run `systemctl status tailscaled` (`sudo systemctl start tailscaled`, then `sudo tailscale up`) and `nmcli connection show` / `iwctl station list` to confirm WiFi is connected.
- Sleep: `omarchy toggle idle status`; the lid setting is `/etc/systemd/logind.conf.d/10-lid.conf` (`host/power/logind-lid.conf`).
- Tailscale key expired: the machine shows as expired in the admin console; re-authenticate with `sudo tailscale up`. Disable key expiry per device (see `docs/remote-access.md`).

## 3. Reachable but SSH refuses
- `ssh -v omarchy-tower` shows where it fails.
- **"Permission denied (publickey)":** is the key loaded? `ssh-add -l` on the client; if empty, `ssh-add`. Is the public key in `~/.ssh/authorized_keys` on the server?
- **"REMOTE HOST IDENTIFICATION HAS CHANGED":** host keys were regenerated. Only after confirming it is your server: `ssh-keygen -R omarchy-tower`.
- **Connection refused / timeout:** at the server, `sudo systemctl status sshd` (`sudo systemctl restart sshd`).

## 4. Locked out by an sshd config mistake (physical access)
```
sudo sshd -t                                   # prints the error, if any
sudo mv /etc/ssh/sshd_config.d/10-hardening.conf /root/    # temporarily remove the hardening
sudo systemctl restart sshd
```
Fix the file (`host/ssh/sshd_config.d/10-hardening.conf` is the reference copy), run `sudo sshd -t`, put it back, restart sshd, and test from a **second** terminal before closing the first. Missing host keys: `sudo ssh-keygen -A`.

## Prevention
- Always test a new SSH login from a second terminal before closing the working one.
- Keep a working session open while changing `sshd` settings.
