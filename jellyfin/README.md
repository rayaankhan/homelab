# Jellyfin

Streams the shows and films on this machine to a browser, the TV, or the Android app. The container can read the media folder only. It cannot see the rest of the SSD.

The recipe is `compose.yaml`. Settings you may change are listed in `.env.example`. On this laptop the defaults in `compose.yaml` are already correct, so a `.env` file is optional.

## Where things are

| Path | In git | What it is |
|---|---|---|
| `compose.yaml` | Yes | How to start Jellyfin |
| `.env.example` | Yes | User id, media path, timezone |
| `.env` | No | Local overrides, only if you create them |
| `config/` | No | Admin account, libraries, watched status. Created on first start |
| `cache/` | No | Artwork and transcode files |
| `/home/rayaan/movies` | No | The shows and films |

`config/` holds the admin password. Leave it out of git.

Docker is installed from the [main README](../README.md). Start here after `docker --version` works.

## This laptop so far

Done:

- Show moved to `/home/rayaan/movies/tv/Game of Thrones (2011)/`, seasons `S01`–`S08`, about 70 GB.
- Compose file pinned to `jellyfin/jellyfin:12.4`.
- Jellyfin started, admin account created, and Shows library added at `/media/tv`.
- Android phone connected over the home Wi-Fi and over Tailscale on mobile data.
- Tailscale installed on both devices and authenticated as `chrissgupta@gmail.com`.

## 1. Media folder

Jellyfin expects this layout. The move is a rename when the destination is on the same disk.

```bash
mkdir -p "/home/rayaan/movies/tv/Game of Thrones (2011)"
mv "/home/rayaan/Downloads/Game of Thrones 2011 S01-S08 1080p HMAX WEB-DL EAC3 Atmos 10-BIT H265"/* \
  "/home/rayaan/movies/tv/Game of Thrones (2011)/"
```

```text
/home/rayaan/movies/tv/Game of Thrones (2011)/S01/Game of Thrones_S01E01_....mkv
```

Inside the container that folder is `/media/tv`.

## 2. Start Jellyfin

From this folder:

```bash
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
sg docker -c "docker compose up -d"
```

That command also runs a one-shot container named `prepare`. Docker creates a missing `config/` or `cache/` as `root`. Jellyfin runs as your user and cannot write those folders, so `prepare` gives them to `JELLYFIN_UID` and exits before the server starts. The same `docker compose up -d` does this again on a new machine. You do not run `chown` yourself.

Port `8096/tcp` is the website, the Android app, and video playback. On this laptop that is `http://127.0.0.1:8096`. A phone on the same Wi-Fi uses `http://<laptop-lan-ip>:8096`.

Port `7359/udp` only announces the server on the home network, so the app can fill in that address for you. After that, sign-in and playback use `8096`. Typing the address yourself means the app never needs `7359`. Do not forward either port on the router.

Optional hardware acceleration on this IdeaPad (Intel UHD). Leave it out on a machine that has no `/dev/dri`.

```yaml
    devices:
      - /dev/dri:/dev/dri
```

## 3. Create the library

On this laptop open `http://127.0.0.1:8096`.

1. Create the admin user.
2. Add a library of type **Shows**.
3. Folder: `/media/tv`.

## 4. Android

Install **Jellyfin** from the Play Store. Add a server:

```text
http://<laptop-lan-ip>:8096
```

The phone and the laptop have to be on the same Wi-Fi. Find the address with:

```bash
hostname -I
```

Sign in with the admin user from step 3.

## 5. Away from home with Tailscale

Tailscale runs on the laptop, while Jellyfin stays in Docker. It gives the laptop a private `100.x.x.x` address that only devices in the same Tailscale network can reach. The connection is encrypted, so Jellyfin can continue using HTTP inside the tunnel. Do not forward port `8096` on the router.

Install Tailscale using its [official Linux installer](https://tailscale.com/kb/1031/install-linux):

```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up
```

The second command prints a sign-in link. Open it and authenticate with the Google account `chrissgupta@gmail.com`, then check the connection and find this laptop's Tailscale address:

```bash
tailscale status
tailscale ip -4
```

On the phone:

1. Install **Tailscale** from the Play Store.
2. Sign in with the same Google account, `chrissgupta@gmail.com`, and enable its VPN connection.
3. In Jellyfin, add the server using the address printed by `tailscale ip -4`:

```text
http://100.x.x.x:8096
```

Turn off Wi-Fi temporarily to test it over mobile data. The laptop must remain powered on, the `jellyfin` container must be running, and Tailscale must be connected on both devices. No router changes are needed.

## 6. Stop and start

Run these commands from `/home/rayaan/Downloads/Projects/homelab/jellyfin`.

Stop Jellyfin, then disconnect this laptop from Tailscale:

```bash
docker compose stop jellyfin
sudo tailscale down
```

`docker compose stop jellyfin` stops the server without deleting its container, configuration, accounts, or watch history. `tailscale down` disconnects the laptop from the private network without uninstalling Tailscale.

Start both again:

```bash
sudo tailscale up
docker compose up -d
```

Check their state:

```bash
tailscale status
docker compose ps
```

Jellyfin can run locally while Tailscale is down. In that state it remains available on the home Wi-Fi, but not through the `100.x.x.x` address from outside the home.

## Run the same folder on another machine

1. Install Docker from the [main README](../README.md).
2. Copy this repo.
3. Put the media on that machine and set `MEDIA_PATH` in `.env` if it is not `/home/rayaan/movies`.
4. From this folder, run `docker compose up -d`.
5. Open port 8096 on that machine's LAN and create the admin user again.

Copy `config/` too only when the new machine should keep the same accounts and watch history. Stop the container before copying it.

The image tag `12.4` exists for this laptop (amd64) and for a Raspberry Pi (arm64). Change the tag in `compose.yaml` when you want a newer Jellyfin, and copy `config/` somewhere safe before that upgrade.

## Values

| Value | Meaning on this laptop |
|---|---|
| `jellyfin/jellyfin:12.4` | Official Jellyfin image. Same tag on amd64 and arm64. |
| `8096:8096/tcp` | Website, Android app, and video playback. |
| `7359:7359/udp` | Home-network announcement so apps can find the server. Playback stays on `8096`. |
| `prepare` | One-shot container. Gives `config/` and `cache/` to user `1000` before Jellyfin starts. |
| `user: 1000:1000` | Linux user `rayaan`. The server runs as this user. |
| `/home/rayaan/movies` mounted at `/media`, read-only | Library path inside Jellyfin is `/media/tv`. |
| `TZ=Asia/Kolkata` | Clock, UTC+5:30. |
| `restart: unless-stopped` | Starts again after a reboot unless you stopped it. |
