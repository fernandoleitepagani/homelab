# files/nextcloud

Nextcloud for files, notes, calendar, contacts and tasks. Immich stays the photo app.

**Status:** written, not deployed. Reached at `http://omarchy-tower:8082` (or the server's LAN IP and port 8082), over plain HTTP.

## What the file does
| Service | Role |
|---|---|
| `app` | Nextcloud (official `nextcloud` image, Apache), port **8082** |
| `db` | Postgres 16, pinned to the major version |
| `redis` | Cache and file locking |
| `cron` | Same image running `/cron.sh`: Nextcloud's background jobs |

## Paths
| Host | Container | Notes |
|---|---|---|
| `/srv/data/nextcloud/html` | `/var/www/html` | App, `config/config.php`, installed apps. Owned by uid 33 (`www-data`) |
| `/srv/data/nextcloud/data` | `/var/www/html/data` | Your files. Owned by uid 33 |
| `/srv/data/nextcloud/db` | Postgres data | Managed by the Postgres container |

If `html` or `data` are not owned by uid 33, every page returns HTTP 503 while the container still shows "Up". See `docs/runbooks/fix-ownership.md`.

## Choices and reasons
- **Official image with Compose, not All-in-One (AIO).** AIO's own docs say it requires a valid domain and HTTPS, and that IP-address or plain-HTTP access will not be supported. With no router access (no port forwarding) and no domain, AIO would need Tailscale HTTPS (`tailscale serve`). You chose plain HTTP, no domain, no extra setup, so the official image fits.
- **Plain HTTP.** Nothing to configure for TLS. Over Tailscale, traffic is encrypted by WireGuard. **On the home WiFi it is not encrypted**, so passwords and files cross the LAN in clear; acceptable at home, but know it.
- **Postgres pinned to major 16** (another database major would break the existing data directory). Everything else uses `latest` (user choice).
- **A cron container** instead of Nextcloud's slower web-triggered jobs.
- **Secrets in `.env`** (database password, admin password), git-ignored.

## Setup on the server
```
mkdir -p /srv/data/nextcloud/{db,html,data}
sudo chown -R 33:33 /srv/data/nextcloud/html /srv/data/nextcloud/data
cp .env.example .env              # set the passwords
docker compose config
docker compose up -d
docker compose logs -f app        # first start takes a minute (installs Nextcloud)
```
Then open `http://omarchy-tower:8082` and log in with `NEXTCLOUD_ADMIN_USER`.

## After the first start
1. **Settings > Administration > Basic settings > Background jobs: choose Cron.**
2. **Install apps** (Apps menu, top right): Calendar, Contacts, Tasks, Notes.
3. Settings > Administration > Overview: read and fix the warnings it lists.
4. **Phone:** the Nextcloud app for files and notes. Calendar and contacts: DAVx5 on Android, or Settings > Calendar/Contacts > Accounts > Add Account (CalDAV/CardDAV) on iOS. Use the server URL with the port; the apps warn about HTTP, accept it.
5. **Trusted domains** are set to `*` (any host name or IP), so the hostname, the LAN IP and the Tailscale IP all work with no variable. Nextcloud does not detect the address by itself: it checks every request's host name against a list as a security measure (it blocks forged Host headers, for example in password-reset links). `*` turns that check off in practice, which is fine on a private LAN or tailnet, but tighten it in `/srv/data/nextcloud/html/config/config.php` (`trusted_domains`) if the server is ever exposed to the internet. Applied on the first start only; later edits go in that file.

## Upgrades
- **Nextcloud can only upgrade one major version at a time** (for example 31 to 32 to 33, never 31 to 33). `latest` jumps to whatever is newest, so if the server was not updated for a long time, pin the next major (`nextcloud:32`) instead of `latest`, run it, then move on.
- Update with the routine in `docs/runbooks/update-stacks.md`. The container upgrades the database and apps on start; watch `docker compose logs -f app`.
- After upgrading, check Settings > Administration > Overview.
- `occ` (admin CLI): `docker compose exec -u www-data app php occ <command>`.
- Note: nothing currently backs up `/srv/data/nextcloud`, and a failed upgrade cannot be rolled back without a copy of the data.
