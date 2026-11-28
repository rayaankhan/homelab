# Homelab

A private home server for:

- Streaming movies and series with Jellyfin.
- Backing up and browsing family photos and videos.
- Accessing services securely from outside the home.
- Managing files from a laptop or phone.
- Adding storage, applications, and replacement hardware without rebuilding everything.

The current server is an Ubuntu laptop. The target design is one Intel mini PC running the applications, connected to a four-bay individual-disk DAS over USB. The laptop is the working pilot and the mini PC is a later migration, not a prerequisite.

## Repository layout

| Path | Status | Purpose |
|---|---|---|
| [`jellyfin/`](jellyfin/README.md) | Working | Jellyfin Compose recipe, operations, and remote download scripts |
| [`remote-access.md`](remote-access.md) | Working | SSH, remote desktop, Tailscale, and phone controls |
| `immich/` | Planned | Private photo/video backup and browsing |
| `monitoring/` | Planned | Disk, service, capacity, backup, and external-heartbeat checks |
| `backup/` | Planned | Versioned local and off-site backups with restore tests |

Each service gets its own directory with `compose.yaml`, `.env.example`, and `README.md`. Secrets, live databases, application state, media, and backups stay outside Git.

## Current system

Hardware:

- Lenovo IdeaPad 3 14ITL6 laptop.
- Ubuntu, user `rayaan` with uid/gid `1000`.
- 256 GB NVMe system disk.
- Seagate/Samsung `ST1000LM024` 1 TB, 2.5-inch SATA HDD.
- A separate Seagate 1 TB external HDD is available but has not been inspected yet.
- The current SATA-to-USB bridge is an Initio `INIC-1618L` USB 2.0 device.

The internal SATA HDD was checked in November 2026:

- SMART reports no bad sectors or failing attributes.
- Previous self-test status was successful.
- Temperature was about 32°C.
- Power-on time was about 9,263 hours.
- It sustained 43–44 MB/s over the USB 2.0 bridge.
- It had about 660 GB free from 931.5 GiB usable.

The disk is fast enough for several ordinary 1080p streams. A USB 3/UASP enclosure should remove the current bridge bottleneck and let the HDD approach its own roughly 80–110 MB/s limit.

Software already working:

- Docker Engine and Docker Compose.
- Jellyfin with Movies and Shows libraries.
- Android playback on the home network.
- Remote playback over Tailscale without router port forwarding.
- SSH from Termux over Tailscale.
- Persistent downloads with tmux.
- Magnet downloads with aria2 for movies and series.
- Telegram attachment downloads with `tdl`.
- OpenSubtitles account/plugin setup.

## Start the current media server

Start Docker, Tailscale, SSH, and Jellyfin:

```bash
sudo systemctl start docker.service docker.socket
sudo systemctl start tailscaled
sudo tailscale up
sudo systemctl start ssh.socket ssh.service

cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose up -d
```

For local-only Jellyfin, Tailscale and SSH are not required:

```bash
sudo systemctl start docker.service docker.socket
cd /home/rayaan/Downloads/Projects/homelab/jellyfin
docker compose up -d
```

The full setup, shutdown, port, Tailscale, and download runbooks are in [`jellyfin/README.md`](jellyfin/README.md).

## Target architecture

```text
Phones, TVs, and laptops
            |
        Home router
            |
     Ethernet connection
            |
         Mini PC
  Linux, Docker, applications
            |
       USB 3.2 cable
            |
       4-bay DAS
    Independent SATA disks
```

The mini PC and DAS together act as the NAS and application server. A separate Raspberry Pi is not needed for primary applications: putting Jellyfin or Immich on a Pi would add another computer, another network hop, and weaker transcoding/photo-processing hardware. A Pi can later run an independent lightweight service such as Pi-hole, Home Assistant, or off-site monitoring.

### Mini PC

Target specification:

- Intel N100/N150 or newer low-power Intel processor.
- Intel integrated GPU with Quick Sync for Jellyfin transcoding.
- 16 GB RAM; Immich recommends at least 8 GB for a smooth experience.
- Replaceable 256 or 512 GB NVMe SSD.
- Gigabit Ethernet minimum; 2.5GbE preferred for future expansion.
- USB 3.2 ports.
- BIOS option to start automatically after power returns.
- Good Linux support.

The NVMe stores Ubuntu/Debian, Docker, application databases, configuration, Jellyfin metadata, Immich PostgreSQL, thumbnails, logs, and transcode cache. Original photos and media remain on the DAS.

256 GB is a workable minimum. 512 GB provides more room for thumbnails, optimized videos, transcodes, updates, and future containers. It is not intended for bulk media.

### DAS

The current candidate is a TerraMaster D4-320 or equivalent:

- Four 2.5/3.5-inch SATA bays.
- USB 3.2 Gen 2.
- Powered and actively cooled.
- Linux support.
- Each disk exposed independently.
- No forced hardware RAID or proprietary disk layout.

When four bays are full, another DAS can connect to a separate USB port on the mini PC. DAS units do not chain through the D4-320. Each should use its own power supply and direct USB connection. At eight or more disks, a larger direct-SATA DIY NAS may become simpler than multiple USB enclosures.

NVMe DAS products exist but are not useful for bulk movies or photo archives. Gigabit Ethernet tops out near 110 MB/s, while even one SATA HDD is generally adequate. NVMe belongs inside the mini PC for latency-sensitive application data.

## Storage design

Use stable mount paths and filesystem UUIDs. Do not configure applications against changing names such as `/dev/sda` or desktop paths such as `/run/media/rayaan/...`.

Planned layout:

```text
/srv/appdata/                 # Mini-PC NVMe
├── jellyfin/
├── immich-postgres/
├── monitoring/
└── compose/

/srv/disks/                   # Individual DAS disks
├── media-1/
│   ├── movies/
│   └── tv/
├── photos-1/
│   └── originals/
└── media-2/                  # Added only when needed

/srv/pool/media/              # Optional mergerfs view across media disks

/srv/backup/                  # Separate external backup drive
```

New long-term Linux data disks should use EXT4. The existing NTFS HDD must not be formatted until all existing data has a verified independent copy.

The internal 1 TB SATA HDD can go directly into the DAS. The external Seagate HDD should initially remain in its enclosure and serve as an independent backup if its health and capacity are suitable. Opening an external drive can void its warranty, and some models have native USB boards rather than removable SATA bridges.

### Adding or replacing storage

A DAS bay is only a slot; it can hold a much larger disk later. When a photo disk fills:

1. Install a larger disk in an empty bay.
2. Copy and verify the complete photo library.
3. Change the stable mount to the new disk.
4. Repurpose the smaller disk only after restore verification.

Independent media disks can later be joined with `mergerfs` so applications see one media path. Files remain on normal standalone filesystems, making drives easier to add, remove, and recover than a striped array.

## Applications

Planned services on the same mini PC:

- **Jellyfin:** movies, series, users, library permissions, playback history, and Quick Sync transcoding.
- **Immich:** private phone photo/video backup, albums, search, people, and per-user libraries.
- **Samba:** server folders accessible from laptops.
- **File Browser:** administrator-only web file management.
- **Tailscale:** encrypted remote access without opening router ports.
- **Restic:** encrypted, versioned backups.
- **SMART monitoring:** disk temperature, bad sectors, and self-tests.
- **Monitoring:** container health, free space, backup age, and external heartbeat.
- **Telegram alerts:** service, disk, and backup warnings.

Applications use bind-mounted folders and separate Compose projects. Another media application such as Plex or Emby can mount the same read-only media folder without moving files.

## Deletion and permissions

Jellyfin should keep media read-only. Streaming users should not be able to erase the underlying library accidentally. An administrator deletes or reorganizes files through Samba, SSH, or File Browser, with a recycle/trash policy where possible.

Immich manages photo deletion through its trash and retention workflow. Deleting a phone's local copy after a confirmed upload does not need to delete the server copy. A two-way synchronization tool propagates deletions and is not a backup.

Users get separate Jellyfin and Immich accounts. Only administrators receive write/delete access to server storage.

## RAID versus backup

RAID improves availability: a service can continue after one disk fails. RAID does not protect against accidental deletion, corruption copied across the array, ransomware, enclosure/controller failure, theft, fire, or power damage.

The initial design uses independent disks because:

- Drives remain individually readable and replaceable.
- A USB reset is less likely to damage an entire array.
- Hardware-controller lock-in is avoided.
- Linux software RAID over USB is not recommended for production.
- Capacity can grow one disk at a time.

For mostly static movie storage, SnapRAID parity may be added later. It can recover a failed media disk after a successful parity sync, but it is not real-time RAID and does not replace backup.

Bay 4 is future primary capacity or optional parity, not the only backup. A backup inside the same DAS shares its enclosure, power supply, controller, and location.

## Reliable photo and video backup

No single disk can guarantee survival. Important photos, personal videos, documents, and application state use the 3-2-1 rule:

- **3 copies:** primary plus two backups.
- **2 storage devices/types:** for example DAS and external HDD.
- **1 off-site copy:** encrypted cloud storage or a rotated HDD stored elsewhere.

Example:

```text
Copy 1: Immich originals on a DAS disk
Copy 2: Versioned Restic snapshots on a separate external HDD
Copy 3: Encrypted cloud backup or an off-site rotated HDD
```

Movies and series are excluded from backup unless they become difficult to replace. Personal data and configuration are always protected.

The backup process must include:

- Original Immich photos and videos.
- Immich PostgreSQL database dumps.
- Immich profile and library data.
- Jellyfin configuration, accounts, and watch history.
- Compose files, local environment settings, secrets, Samba configuration, and monitoring rules.

Caches, transcodes, incomplete downloads, and regeneratable thumbnails do not require backup.

Recommended retention:

- 7 daily snapshots.
- 8 weekly snapshots.
- 12 monthly snapshots.
- Deleted files retained for at least 90 days.

Reliability checks:

- Daily database and file backups.
- Alert when no successful backup is recorded within 24 hours.
- Weekly repository integrity checks.
- Weekly SMART short tests and monthly long tests.
- Alerts for bad/pending sectors, high temperatures, low space, and missing disks.
- Quarterly restoration of random photos/videos.
- Periodic test restoration of Immich and Jellyfin state.
- External missed-heartbeat monitoring, because a powered-off server cannot send its own Telegram alert.

Encrypted backup recovery keys must exist in both a password manager and a separate offline emergency copy.

### NVMe failure

If the mini-PC NVMe fails:

1. Replace the NVMe and reinstall Linux/Docker.
2. Restore Compose projects, secrets, and application configuration.
3. Restore the Immich database and Jellyfin state.
4. Reconnect the unchanged DAS.
5. Start the containers and verify libraries.

The local external HDD is sufficient for an NVMe-only failure. A small encrypted cloud copy of configuration and database dumps also protects against theft, fire, or simultaneous local damage. Immich restoration always requires both its database and the matching original files.

## Power and networking

- Connect the mini PC to the router using Ethernet.
- Keep the DAS on a direct USB connection.
- Protect the mini PC, DAS, and router with a 600–1000 VA UPS.
- Prefer a UPS with USB monitoring so Linux can shut down cleanly.
- Keep at least 15–20% free space on every active filesystem.
- Do not expose Jellyfin, Immich, SSH, or administration ports directly to the public internet; use Tailscale.

A mini PC and a few sleeping/active HDDs should generally consume about 20–40 W, excluding the router and UPS losses.

## Approximate staged cost

Prices are planning ranges observed in India in November 2026 and must be checked before purchase.

Current laptop phase:

- USB 3/UASP enclosure for the existing 2.5-inch HDD: about ₹400–₹1,000.
- Existing laptop and drives: already owned.
- Software: free.

Dedicated server, excluding new HDDs:

- N100/N150 mini PC with 16 GB RAM and 256/512 GB NVMe: ₹28,000–₹35,000.
- Four-bay individual-disk DAS: ₹16,000–₹22,000.
- 600–1000 VA UPS: ₹3,000–₹5,000.
- Ethernet and USB cabling: ₹1,000–₹3,000.
- Expected subtotal: ₹48,000–₹65,000.

Storage:

- 2 TB CMR/NAS HDD: roughly ₹8,000–₹10,000.
- 4 TB CMR/NAS HDD: roughly ₹11,000–₹15,000.
- A backup drive must eventually be at least as large as all protected personal data.

A complete mini-PC/DAS system with one 4 TB primary disk and one independent 4 TB backup is expected to total roughly ₹70,000–₹95,000. It does not need to be purchased at once.

## Implementation phases

### Phase 1: current laptop

1. Inventory and independently back up irreplaceable data already on both 1 TB drives.
2. Replace the USB 2 bridge with a USB 3/UASP enclosure.
3. Mount storage through stable UUID paths.
4. Keep Jellyfin and remote-download workflows working.
5. Prevent lid-close suspend and add log rotation/capacity checks.

### Phase 2: photo backup

1. Add Immich with PostgreSQL on the SSD and originals on external storage.
2. Configure phone uploads, users, trash, and quotas.
3. Add versioned backup to the separate external HDD.
4. Test complete photo and database restoration before deleting phone originals.

### Phase 3: dedicated hardware

1. Buy the mini PC, four-bay DAS, and UPS.
2. Install Linux and clone this repository.
3. Move the SATA HDD into the DAS.
4. Restore application state and start the same Compose projects.
5. Verify playback, uploads, deletion protection, backup, and reboot recovery.

### Phase 4: growth

1. Add larger CMR disks only near 75–80% capacity.
2. Add `mergerfs` for multi-disk media when required.
3. Add off-site backup for critical personal data.
4. Consider SnapRAID parity for replaceable static media.
5. Consider a second DAS or direct-SATA DIY NAS only when the first four bays are insufficient.

## Reference documentation

- [Jellyfin hardware selection](https://jellyfin.org/docs/general/administration/hardware-selection/)
- [Jellyfin Intel hardware acceleration](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/intel/)
- [Immich requirements](https://docs.immich.app/install/requirements/)
- [Immich backup and restore](https://docs.immich.app/administration/backup-and-restore/)
- [OpenMediaVault RAID guidance](https://docs.openmediavault.org/en/latest/administration/storage/raid.html)
- [Tailscale documentation](https://tailscale.com/kb/)

## Host setup

Docker packages on Ubuntu/Debian:

```bash
sudo apt update
sudo apt install -y docker.io docker-compose-v2
```

Allow the current user to run Docker:

```bash
sudo usermod -aG docker "$USER"
```

The group change applies after signing out and back in. On this laptop, `rayaan` is already in the `docker` group.

## Migration to another machine

1. Install Linux and Docker.
2. Clone this repository.
3. Mount storage at the documented stable paths.
4. Restore application configuration and databases.
5. Copy each service's `.env.example` to its untracked `.env` and set machine-specific paths.
6. Start and verify one Compose project at a time.

The repository is the recipe, the NVMe contains replaceable live application state, the DAS contains primary data, and independent backups make both recoverable.
