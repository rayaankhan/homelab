# Jellyfin

Streams the shows and films on this machine to a browser, the TV, or the Android app. The container can read the media folder only. It cannot see the rest of the SSD.

The recipe is `compose.yaml`. Settings you may change are listed in `.env.example`. On this laptop the defaults in `compose.yaml` are already correct, so a `.env` file is optional.

## Where things are

| Path | In git | What it is |
|---|---|---|
| `compose.yaml` | Yes | How to start Jellyfin |
| `download-movie.sh` | Yes | Download a magnet to staging, then move completed files into the Movies library |
| `download-series.sh` | Yes | Download a series magnet to staging, then move completed folders/files into the TV library |
| `download-telegram-movie.sh` | Yes | Download a Telegram message attachment to staging, then move it into the Movies library |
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
- Movies library added at `/media/movies`; remote downloads with aria2 and tmux are working.
- Telegram downloads use `tdl` and the authenticated session stored outside git under `~/.tdl`.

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

Jellyfin can be stopped by itself:

```bash
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose stop jellyfin
```

To stop all homelab and remote-access services in one shot, run this from a local terminal on the laptop. Do not run it over SSH or Tailscale: the command intentionally disconnects both.

```bash
cd /home/rayaan/Downloads/Projects/homelab/jellyfin

# Jellyfin: release 8096/tcp and 7359/udp.
docker compose stop jellyfin

# Close idle persistent download shells. Active downloads would be stopped.
tmux kill-session -t movie 2>/dev/null || true
tmux kill-session -t series 2>/dev/null || true
tmux kill-session -t telegram 2>/dev/null || true

# Old default Apache site: release port 80.
sudo systemctl stop apache2

# Phone mouse/keyboard integration: release port 1716.
gnome-extensions disable gsconnect@andyholmes.github.io

# Remote shell: stop both the service and its socket to release port 22.
sudo systemctl stop ssh.service ssh.socket

# Private network: disconnect and release Tailscale's listeners.
sudo tailscale down
sudo systemctl stop tailscaled
```

This stops services without uninstalling them or deleting Jellyfin configuration, accounts, watch history, media, or Tailscale identity. Apache is unrelated to Jellyfin; omit its line if an older local website still needs it.

Start everything again in one shot:

```bash
sudo systemctl start tailscaled
sudo tailscale up

sudo systemctl start ssh.socket ssh.service
gnome-extensions enable gsconnect@andyholmes.github.io
sudo systemctl start apache2

cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose up -d
```

tmux sessions are not started by this block. The download workflows create or reattach them only when needed with `tmux new -A -s movie`, `tmux new -A -s series`, or `tmux new -A -s telegram`.

Check the state and listening ports:

```bash
docker compose ps
tailscale status
tmux list-sessions 2>&1 || true
systemctl is-active apache2 ssh tailscaled docker
ss -lntup
```

The expected project ports are `80` for Apache, `22` for SSH, `1716` for GSConnect, `7359` and `8096` for Jellyfin, and `41641` for Tailscale. Ports such as `53`, `631`, `5353`, and `3702` belong to normal Ubuntu DNS, printing, browser, and file-discovery services.

Jellyfin can run locally while Tailscale is down. In that state it remains available on the home Wi-Fi, but not through the `100.x.x.x` address from outside the home.

## 7. Download a movie remotely

Only use this workflow for content you are authorized to download. The script asks for a magnet URL, downloads into a staging folder, and moves completed files into `/home/rayaan/movies/movies`. Staging prevents Jellyfin from scanning a partial download.

Install the laptop dependencies once:

```bash
sudo apt install -y aria2 tmux
```

In Termux on the phone, install SSH and connect to the laptop over Tailscale:

```bash
pkg install openssh
ssh rayaan@100.126.237.124
```

Start or reattach a persistent terminal, then run the script:

```bash
tmux new -A -s movie
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
./download-movie.sh
```

Paste the magnet URL at the prompt and press Enter. The URL is hidden while pasting. The script rejects empty or non-magnet input and refuses to overwrite an existing item in the Movies library.

Detach without stopping the download by pressing `Ctrl+B`, releasing both keys, and then pressing `D`. Reconnect later with:

```bash
ssh rayaan@100.126.237.124
tmux attach -t movie
```

After aria2 succeeds, the script moves the torrent's own top-level file or folder into the Movies library. Jellyfin has real-time monitoring enabled with a 60-second delay, so the new item should normally appear within one or two minutes. The fallback **Scan Media Library** task runs every 12 hours and can also be started manually from **Dashboard → Scheduled Tasks**.

If the download is interrupted or moving fails, the script prints the staging path and leaves the files there. It never moves a partial download into Jellyfin.

## 8. Download a series remotely

The series script also asks only for a magnet URL. It stages the complete torrent and then moves the torrent's own top-level folder or files into `/home/rayaan/movies/tv`.

Run it in a separate persistent tmux session:

```bash
tmux new -A -s series
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
./download-series.sh
```

Paste the series magnet URL and press Enter. The link is hidden while pasting. Detach without stopping the download with `Ctrl+B`, then `D`, and reconnect later with:

```bash
ssh rayaan@100.126.237.124
tmux attach -t series
```

For reliable Jellyfin matching, prefer torrents that contain a show folder and season folders, for example:

```text
Show Name (2024)/
└── S01/
    ├── Show Name - S01E01.mkv
    └── Show Name - S01E02.mkv
```

The script preserves the torrent's names and structure, refuses to overwrite an existing TV library item, and never moves a partial download. Jellyfin should detect the completed series within one or two minutes.

## 9. Download a Telegram movie remotely

[`tdl`](https://docs.iyear.me/tdl/) is a third-party Telegram CLI. It can download attachments from message links that the authenticated Telegram account is allowed to access. Only download content you are authorized to obtain.

Install `tdl` once from a temporary directory so its extracted documentation does not land in this repo:

```bash
cd /tmp
curl -sSL https://docs.iyear.me/tdl/install.sh | sudo bash
```

Run the script inside a persistent tmux session:

```bash
tmux new -A -s telegram
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
./download-telegram-movie.sh
```

Paste a message link copied from Telegram, such as `https://t.me/channel/123`. The first run starts Telegram's code-based login if no local `tdl` session exists; later runs ask only for the URL. The Telegram session is stored under `~/.tdl` and must never be committed or shared.

The script preserves Telegram's filename when one exists, otherwise it uses the message ID. It downloads to `~/Downloads/telegram`, refuses to overwrite an existing library item, and moves only successful downloads into `/home/rayaan/movies/movies`. Jellyfin then detects the new file through the same real-time monitoring used by the magnet script.

Detach with `Ctrl+B`, then `D`. Reconnect with:

```bash
ssh rayaan@100.126.237.124
tmux attach -t telegram
```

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
| `download-movie.sh` | Runs on the host, stages an aria2 download, then moves completed files into `/home/rayaan/movies/movies`. |
| `download-series.sh` | Runs on the host, stages an aria2 download, then moves completed folders/files into `/home/rayaan/movies/tv`. |
| `download-telegram-movie.sh` | Uses the local `tdl` session to stage and move a Telegram attachment into the Movies library. |
| `TZ=Asia/Kolkata` | Clock, UTC+5:30. |
| `restart: unless-stopped` | Starts again after a reboot unless you stopped it. |
