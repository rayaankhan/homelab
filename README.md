# Homelab

Each service lives in its own folder with a Compose file, a settings example, and a README. This file is the machine setup those folders share. Video files and live server data stay on the machine, outside git.

| Folder | Service | What it does |
|---|---|---|
| [`jellyfin/`](jellyfin/README.md) | Jellyfin | Stream the local show library to the TV and phone on the home network |

A new service is a new folder with `compose.yaml`, `.env.example`, and `README.md`. Shared machine setup stays here.

Remote control of this desktop from an Android phone is in [`remote-access.md`](remote-access.md). That includes the screen, a shell, and using the phone as a mouse. The mouse works over Tailscale and does not work on the home Wi-Fi. Commands to ignore lid-close suspend are in that file too. They have not been tested. Tailscale setup is shared with Jellyfin and lives in [`jellyfin/README.md`](jellyfin/README.md#5-away-from-home-with-tailscale).

## Prerequisites

On this laptop:

- Ubuntu, user `rayaan` (uid `1000`)
- GitHub CLI logged in as `rayaankhan` for this repo
- Docker Engine 29.1.3 and Compose 2.40.3 are installed. User `rayaan` is in the `docker` group. An already-open terminal still needs `sg docker -c "..."` until you log out and back in.
- Media disk path `/home/rayaan/movies`

## Steps on this laptop

Done:

1. Private repo: https://github.com/rayaankhan/homelab
2. Jellyfin recipe in [`jellyfin/`](jellyfin/README.md)
3. Show moved to `/home/rayaan/movies/tv/Game of Thrones (2011)/`

Docker's packages are installed:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
```

Your user was added to the `docker` group with:

```bash
sudo usermod -aG docker "$USER"
```

That is already done on this laptop. Open terminals from before that command do not see the new group. `sg docker -c "..."` uses it immediately. After you log out and back in, plain `docker` works in a new terminal.

Do this now. Start Jellyfin, then create the library. The detail is in [`jellyfin/README.md`](jellyfin/README.md):

```bash
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
sg docker -c "docker compose up -d"
```

Then open `http://127.0.0.1:8096`, create the admin user, and add a Shows library at `/media/tv`.

## On another machine

1. Install Docker with the commands above. Package names are for Ubuntu or Debian.
2. Clone this repo.
3. Follow that machine's service README. Set `MEDIA_PATH` in the service `.env` if the media folder is different.
