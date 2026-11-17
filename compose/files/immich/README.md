# files/immich

Immich: server, machine-learning, Postgres, Redis. Own stack because it is heavy and has its own database. Chosen over Nextcloud (see `../../README.md`).

**Status:** not written yet.

## Notes
- Machine learning is the part to watch on 4 GB of VRAM; it can run on the CPU or be limited.
- The photo library must be included in restic backups. Immich is an app on top of the files, not a backup.
