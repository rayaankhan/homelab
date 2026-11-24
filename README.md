# Homelab

Small services that run at home. This repo stores the recipe. It does not store the video files or the live server database.

## What is saved where

| Path | In git | What it is |
|---|---|---|
| `jellyfin/compose.yaml` | Yes | How to start Jellyfin |
| `jellyfin/.env.example` | Yes | Settings you can change |
| `jellyfin/.env` | No | Your local overrides, if you create them |
| `jellyfin/config/` | No | Accounts, libraries, watched status. Created on first start |
| `jellyfin/cache/` | No | Artwork and transcode cache |
| `/home/rayaan/movies` | No | The shows and films |

`config/` holds passwords and API keys. Leave it out of git. Back it up by copying the folder when you care about accounts and watch history.

## Jellyfin on this laptop

Media is mounted read-only. The container can see `/media` only, not the rest of the SSD.

1. Put the show in a library folder. This is a rename on the same disk:

   ```bash
   mkdir -p "/home/rayaan/movies/tv/Game of Thrones (2011)"
   mv "/home/rayaan/Downloads/Game of Thrones 2011 S01-S08 1080p HMAX WEB-DL EAC3 Atmos 10-BIT H265"/* \
     "/home/rayaan/movies/tv/Game of Thrones (2011)/"
   ```

   Expected layout:

   ```text
   /home/rayaan/movies/tv/Game of Thrones (2011)/S01/Game of Thrones_S01E01_....mkv
   ```

2. Install Docker Engine and the Compose plugin, then from `jellyfin/`:

   ```bash
   docker compose up -d
   ```

   Optional overrides go in `jellyfin/.env`, copied from `.env.example`.

3. On this laptop, open `http://127.0.0.1:8096`. Create the admin user. Add a library of type Shows and choose `/media/tv`.

4. On Android, install Jellyfin from the Play Store. Add the server `http://<laptop-lan-ip>:8096` and sign in. The phone and the laptop need to be on the same Wi-Fi. Find the address with `hostname -I`.

The router is not involved. Do not forward port 8096 to the internet. Playback away from home is a later Tailscale step, using this same server.

## Run it again on another machine

1. Install Docker and the Compose plugin.
2. Copy this repo.
3. Put the media on that machine, or attach the disk, and set `MEDIA_PATH` in `jellyfin/.env` if the folder is not `/home/rayaan/movies`.
4. From `jellyfin/`, run `docker compose up -d`.
5. Open port 8096 on that machine's LAN and create the admin user again.

Copy `jellyfin/config/` as well only when the new machine should keep the same accounts and watch history. Copy it while the container is stopped.

The image tag is `jellyfin/jellyfin:12.4`, which exists for both this laptop (amd64) and a Raspberry Pi (arm64). Change the tag in `compose.yaml` on purpose when you want a newer Jellyfin. Back up `config/` before that upgrade.

## Laptop notes

This IdeaPad has an Intel i3-1115G4 and UHD graphics. Files the TV can play directly are sent as-is. Audio conversion is fine. Turning on Intel hardware acceleration means adding the GPU device to `compose.yaml` on this laptop only:

```yaml
    devices:
      - /dev/dri:/dev/dri
```

Leave that out of the copy you take to a machine without `/dev/dri`.
