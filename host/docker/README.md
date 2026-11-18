# host/docker

Docker's storage (`data-root`) moves from the default `/var/lib/docker` (128 GB system disk, encrypted) to `/srv/docker` on the 2 TB SSD. Reason: images, layers and volumes grow quickly and would fill the small system disk.

`daemon.json` here is the target `/etc/docker/daemon.json`: the new `data-root`, log rotation (`local` driver, 10 MB x 3 files per container, so chatty containers cannot fill the disk) and the `nvidia` runtime that Jellyfin needs. `nvidia-ctk runtime configure --runtime=docker` writes the same file, so merge, don't overwrite blindly (`cat /etc/docker/daemon.json` first).

## Migration (on the server, do it before deploying any stack)
```
sudo systemctl stop docker docker.socket
sudo mkdir -p /srv/docker
sudo rsync -aHAX /var/lib/docker/ /srv/docker/        # skip if Docker is fresh/empty
sudo cp /etc/docker/daemon.json /etc/docker/daemon.json.bak   # if one exists
sudo cp daemon.json /etc/docker/daemon.json
sudo systemctl start docker
docker info | grep 'Docker Root Dir'                   # must print /srv/docker
docker run --rm hello-world
```
Once it works and containers look right, remove the old copy: `sudo rm -rf /var/lib/docker` (only after checking `docker ps -a` and `docker images`).

## Notes
- Log settings only apply to containers created after the change; recreate existing ones (`docker compose up -d --force-recreate`).
- `/srv` must be mounted before Docker starts. It is a normal fstab mount, so this holds; if the disk ever fails to mount, Docker would silently create an empty `/srv/docker` on the system disk.

## Also move containerd's storage (images)
With the containerd image store (`docker info` shows `Storage Driver: overlayfs`), image layers live in `/var/lib/containerd`, which `data-root` does not move. On 2026-11-18 this filled the 128 GB system disk. Move it too, before pulling any image:
```
sudo systemctl stop docker docker.socket containerd
sudo mkdir -p /srv/containerd /etc/containerd
sudo rsync -aHAX /var/lib/containerd/ /srv/containerd/     # skip if empty
echo "root = \"/srv/containerd\"" | sudo tee /etc/containerd/config.toml   # or set the top-level root line in an existing file
sudo systemctl start containerd docker
sudo rm -rf /var/lib/containerd/*                           # only after docker images still lists everything
```
Check: `findmnt -t overlay` must show `/srv/containerd/...` paths.
