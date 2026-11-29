# Homelab

The current project is a Jellyfin media server running on an Ubuntu laptop. It supports local and remote streaming plus phone-controlled downloads.

The chosen long-term design is kept in [`future-plan.md`](future-plan.md), while [`decision-log.md`](decision-log.md) records the alternatives considered and why each decision was made. Neither document is a prerequisite for operating the current server.

## What currently works

- Docker Engine and Docker Compose.
- Jellyfin with Movies and Shows libraries.
- Playback from laptops and phones on the home network.
- Remote playback through Tailscale without public port forwarding.
- SSH access from Termux through Tailscale.
- Persistent terminal sessions with tmux.
- Movie and series magnet downloads with aria2.
- Telegram attachment downloads with `tdl`.
- OpenSubtitles integration.

## Current hardware

- Lenovo IdeaPad 3 14ITL6 laptop running Ubuntu.
- User `rayaan`, with uid/gid `1000`.
- 256 GB NVMe system disk.
- Seagate/Samsung `ST1000LM024` 1 TB, 2.5-inch SATA HDD.
- A separate Seagate 1 TB external HDD that has not yet been inspected.
- Current Initio `INIC-1618L` USB 2.0 SATA bridge.

The internal SATA HDD was checked in November 2026:

- SMART reported no failing attributes or bad sectors.
- Its previous self-test completed successfully.
- Temperature was approximately 32°C.
- Power-on time was approximately 9,263 hours.
- It sustained 43–44 MB/s through the USB 2.0 bridge.
- Approximately 660 GB of its 931.5 GiB usable capacity was free.

The disk is fast enough for several ordinary 1080p streams. The planned USB 3/UASP enclosure should remove the bridge bottleneck and allow roughly 80–110 MB/s, subject to verification after it arrives.

## Repository layout

| Path | Purpose |
|---|---|
| [`jellyfin/`](jellyfin/README.md) | Jellyfin Compose setup, operations, and download scripts |
| [`remote-access.md`](remote-access.md) | SSH, Tailscale, remote desktop, and phone access |
| [`future-plan.md`](future-plan.md) | Chosen future architecture and implementation roadmap |
| [`decision-log.md`](decision-log.md) | Options considered, current decisions, reasoning, and reconsideration triggers |
| [`lenovo-thinkcentre-naming.md`](lenovo-thinkcentre-naming.md) | How to decode ThinkCentre, Neo, ThinkStation, chassis, CPU, generation, and MTM names |
| [`hardware-inventory.md`](hardware-inventory.md) | Verified, untested, purchased, and planned hardware |
| [`project-spending.md`](project-spending.md) | Actual purchase ledger, current total, and future recording rules |

Secrets, live databases, application state, media, and backups must remain outside Git.

## Start the media server

For Jellyfin on the home network only:

```bash
sudo systemctl start docker.service docker.socket
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose up -d
```

For Jellyfin, remote Tailscale access, and remote SSH:

```bash
sudo systemctl start docker.service docker.socket
sudo systemctl start tailscaled
sudo tailscale up
sudo systemctl start ssh.socket ssh.service

cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose up -d
```

The complete setup, shutdown, port, Tailscale, troubleshooting, and download instructions are in [`jellyfin/README.md`](jellyfin/README.md).

## Stop the media server

Stop Jellyfin:

```bash
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose stop jellyfin
```

Stop remote access:

```bash
sudo tailscale down
sudo systemctl stop tailscaled
sudo systemctl stop ssh.socket ssh.service
```

Stop Docker after its containers have been stopped:

```bash
sudo systemctl stop docker.socket docker.service
```

## Host setup

Install Docker and Docker Compose on Ubuntu:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
```

Allow the current user to run Docker commands:

```bash
sudo usermod -aG docker "$USER"
```

The group membership takes effect after signing out and back in or restarting. Membership in the `docker` group effectively grants root-level control of the machine, so only trusted users should be added.

## Git as the source of truth

Git records the reproducible setup:

- Compose files and pinned image versions.
- Scripts and service definitions.
- Example environment files without secrets.
- Port, storage, backup, monitoring, and recovery documentation.

Git does not replace backups. Media, databases, secrets, Jellyfin state, and other live application data must be backed up separately.

This separation makes a future server migration predictable:

1. Install the operating system, Docker, and Git.
2. Mount storage at the documented paths.
3. Clone this repository.
4. Restore application data, databases, and secrets from backup.
5. Start and verify each Compose project.
