# media/books

Audiobookshelf (audiobooks, podcasts) and Calibre-Web-Automated (ebooks). Small independent apps grouped in one file.

**Status:** written, not deployed (needs `/srv` folders created on the server).

## Services
| Service | Port | Purpose |
|---|---|---|
| Audiobookshelf | 13378 | Audiobooks and podcasts |
| Calibre-Web-Automated (CWA) | 8083 | Ebooks: OPDS, Kindle/KOReader sync, watch-folder import. Kept over Booklore for maturity and its Calibre-compatible library |

## Paths
| Host | Container | Notes |
|---|---|---|
| `/srv/media/audiobooks` | Audiobookshelf `/audiobooks` | Writable |
| `/srv/media/podcasts` | Audiobookshelf `/podcasts` | Writable: it downloads episodes |
| `/srv/media/books/library` | CWA `/calibre-library` | The Calibre library (CWA creates it on first run) |
| `/srv/media/books/ingest` | CWA `/cwa-book-ingest` | Drop ebooks here; CWA imports and removes them |
| `/srv/data/<service>` | each service's config/database | Service data lives under `/srv/data` |

## Choices and reasons
- Audiobooks and podcasts have their own folders under `/srv/media`, so podcast downloads never mix into the Calibre library.
- Books use `books/library` plus `books/ingest`, keeping the watch folder on the same filesystem as the library.
- `PUID`/`PGID` come from `.env`. Audiobookshelf uses a `user:` directive (as in its official compose file; it has no PUID/PGID support), CWA uses `PUID/PGID` environment variables.
- Verified against upstream: the CWA image is `crocodilestick/calibre-web-automated` (an earlier draft had a wrong name), and its `/config`, `/cwa-book-ingest` and `/calibre-library` volumes match its README.
- Images use `latest` (user choice). The CWA book downloader (a separate project) is not included.

## Setup on the server
```
mkdir -p /srv/media/{audiobooks,podcasts} /srv/media/books/{library,ingest}
mkdir -p /srv/data/{audiobookshelf/config,audiobookshelf/metadata,calibre-web-automated}
cp .env.example .env
docker compose config
docker compose up -d
```
First run: create the admin account in each web UI. Change CWA's default login immediately (see its README).
