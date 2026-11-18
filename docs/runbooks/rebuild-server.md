# Runbook: rebuild the server from scratch

For a dead system disk, a fresh Omarchy install, or moving to new hardware. Later this is replaced by the Ansible roles (`ansible/`). Config and data live in `/srv/data` and `/srv/media` on the 2 TB disk, so if that disk survived, most state is intact.

1. **Install Omarchy** on the system disk.
2. **Mount the 2 TB disk at `/srv`** (fstab by UUID, option `nofail`). If it survived, keep its data; do not format it.
3. **SSH:** `sudo pacman -S --needed openssh`, `sudo systemctl enable --now sshd`, install `host/ssh/sshd_config.d/10-hardening.conf` (replace the username if it differs), `sudo ssh-keygen -A`, `sudo sshd -t`, restart sshd. Copy your public key over (`ssh-copy-id`) first, and test from a second terminal.
4. **Power:** `host/power/logind-lid.conf` to `/etc/systemd/logind.conf.d/10-lid.conf`; `omarchy toggle idle stay-awake`.
5. **Tailscale:** install, `sudo systemctl enable --now tailscaled`, `sudo tailscale up`. Re-authenticating creates a new machine entry, so remove the old `omarchy-tower` from the admin console first or the name becomes `omarchy-tower-1`. Disable key expiry on the device.
6. **Docker, `data-root` and NVIDIA:** follow `docs/runbooks/server-prep.md` steps 1-2.
7. **Repo, folders and `.env` files:** `server-prep.md` steps 3-5. `.env` files are not in git; recreate them (passwords are lost unless you saved them: Immich's `DB_PASSWORD` must match the existing database, so if you restore the old `/srv/data/immich/postgres` folder, you need the old password).
8. **Deploy the stacks in order** (verify each before the next): Immich, Jellyfin, `media`, `media/books`, `network` extras, `ops`. See `server-prep.md` part B.
9. **Re-check the app settings** that live in the apps' own databases (kept in `/srv/data`): Jellyfin NVENC, arr root folders, qBittorrent limits and password.
