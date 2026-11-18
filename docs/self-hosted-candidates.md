# Self-hosted candidates: files, notes, calendar, tasks, contacts, sync, device integration

**Status:** **Nextcloud was chosen** for files, notes, calendar, contacts and tasks (install method still to decide); the rest of this page is the original comparison, kept for reference. Compiled from general knowledge, not checked against current releases: before choosing, verify each project's maintenance status and Docker image, as in `compose/README.md`. Constraints: Tailscale-only access, a WiFi laptop that also runs Jellyfin, Immich and the arr apps, so light services are preferred.

## Files and sync
| Service | Weight | Notes |
|---|---|---|
| Syncthing | very light | Peer-to-peer folder sync. No web file browser, no central copy. Sync, not backup (replicates deletions). No official iOS app |
| Seafile | light | Central server with sync clients, web UI, selective sync, mobile apps for both OSes |
| Nextcloud | heavy | Files, calendar, contacts, notes, office documents, many apps. Most capable, highest maintenance |

## Calendar and contacts
| Service | Weight | Notes |
|---|---|---|
| Baikal | light | CalDAV/CardDAV with a small admin UI |
| Nextcloud | heavy | Includes calendar and contacts |

## Notes
| Service | Weight | Notes |
|---|---|---|
| Obsidian vault + Syncthing | none (just sync) | Plain Markdown files; no server needed |
| Joplin Server | light | Sync server for Joplin clients, end-to-end encryption available |
| Memos | very light | Quick-capture notes with a web UI |
| Trilium (TriliumNext) | light | Hierarchical knowledge base |
| Outline | heavy | Team wiki; needs extra services |

## Tasks
| Service | Weight | Notes |
|---|---|---|
| Vikunja | light | Task lists with CalDAV support |
| Planka | light | Kanban boards |
| Taskwarrior + sync server | very light | Command-line tasks, fits the terminal workflow |

## Device integration
| Service | Notes |
|---|---|
| Home Assistant | Smart home and device automation. Planned, not implemented now (see `compose/ops`) |
| Tailscale | Already in use for reaching everything |
| KDE Connect / GSConnect | Phone-to-laptop notifications and file sharing on the same network, not a server |

## Also worth considering
- Vaultwarden (Bitwarden-compatible password manager): light, and valuable if you want your own password sync.

## Likely combos
- **Single all-in-one:** Nextcloud (files, calendar, contacts, notes, tasks in one place; heaviest).
Decision: Nextcloud (see `decisions.md`).

## Syncing notes (Obsidian) with few conflicts
Syncthing, Seafile and Nextcloud sync **whole files**. They cannot merge two edits to the same file, so edits made on two devices before a sync produce a conflict copy. Syncthing on phones also runs only while the app is allowed to run in the background, which is why changes can arrive late. Options, from least to most change (verify current status before choosing):
| Option | Merges edits? | Notes |
|---|---|---|
| Syncthing, tuned | No (conflict copies) | Add `.obsidian/workspace*.json` to `.stignore` (the usual source of conflicts), keep the Android app always running (battery exemption), use a short rescan interval |
| Obsidian Self-hosted LiveSync (community plugin) + CouchDB | Yes, per note, near real time | One CouchDB container on the server; plugin on every device; optional end-to-end encryption. Best fit for Obsidian |
| Obsidian Sync (official, paid, hosted) | Yes | Not self-hosted |
| Server-side notes apps (Joplin Server, SilverBullet, Memos) | Per-note or single copy | Different apps from Obsidian, not drop-in |
