# Homelab

Each service lives in its own folder with a Compose file, a settings example, and a README. This file is the machine setup those folders share. Video files and live server data stay on the machine, outside git.

| Folder | Service | What it does |
|---|---|---|
| [`jellyfin/`](jellyfin/README.md) | Jellyfin | Stream the local show library to the TV and phone on the home network |

A new service is a new folder with `compose.yaml`, `.env.example`, and `README.md`. Shared machine setup stays here.

## Prerequisites

On this laptop:

- Ubuntu, user `rayaan` (uid `1000`)
- GitHub CLI logged in as `rayaankhan` for this repo
- Docker Engine and the Compose plugin (not installed yet)
- Media disk path `/home/rayaan/movies`

## Steps on this laptop

Done:

1. Private repo: https://github.com/rayaankhan/homelab
2. Jellyfin recipe in [`jellyfin/`](jellyfin/README.md)
3. Show moved to `/home/rayaan/movies/tv/Game of Thrones (2011)/`

Do this now. Install Docker. These commands need your password:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
sudo usermod -aG docker "$USER"
```

`usermod` applies to new logins. The service READMEs use `sg docker -c "..."` so the same terminal can start a container without logging out.

Check:

```bash
docker --version
docker compose version
```

After Docker is installed, follow [`jellyfin/README.md`](jellyfin/README.md) from "Start Jellyfin": start the container, create the admin user, add the Shows library, then connect the Android app.

## On another machine

1. Install Docker with the commands above. Package names are for Ubuntu or Debian.
2. Clone this repo.
3. Follow that machine's service README. Set `MEDIA_PATH` in the service `.env` if the media folder is different.
