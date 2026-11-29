# Future Homelab Plan

This is the chosen target design and implementation roadmap. None of it is required for the current laptop-based Jellyfin setup.

The alternatives considered, reasons for each decision, and conditions for revisiting them are recorded separately in [`decision-log.md`](decision-log.md).

## Chosen platform

- Use **Ubuntu Server LTS** on a future dedicated server.
- Use **Docker Compose**, with this Git repository as the source of truth.
- Use **Cockpit** as a browser-based server dashboard.
- Do not introduce Proxmox, Kubernetes, application replicas, MetalLB, or an ingress controller unless a real need develops.
- Keep media and personal data on independently mounted disks, separate from application state.
- Protect irreplaceable data with backups; do not treat RAID as backup.

Permanent configuration should be changed in Git and then deployed. Cockpit is primarily for observing the server, disks, logs, and services, plus emergency operations.

Git should contain Compose files, pinned versions, scripts, mount definitions, service definitions, monitoring rules, firewall configuration, `.env.example` files, and recovery instructions. It must not contain secrets, media, databases, live application state, or backups.

## Why Ubuntu Server and Cockpit

Ubuntu Server is already a server operating system. It has broad hardware support, extensive documentation, and first-class support for the Docker Compose applications planned here.

Cockpit adds browser pages for:

- CPU, memory, network, and disk activity.
- Storage and filesystem status.
- System services and logs.
- Software updates and terminal access.

Cockpit does not become the source of truth and does not replace the Jellyfin or Immich dashboards.

## Target architecture

```text
Phones, TVs, and laptops
            |
        Home router
            |
         Ethernet
            |
         Mini PC
 Ubuntu Server, Docker, applications
            |
       USB 3.2 cable
            |
       4-bay DAS
    Independent SATA disks
```

The mini PC and DAS together become the NAS and application server. A Raspberry Pi is not needed for the primary applications, although one could later host an independent lightweight service.

### Mini PC target

- Intel N100/N150 or a newer low-power Intel processor.
- Intel integrated GPU with Quick Sync for Jellyfin transcoding.
- 16 GB RAM.
- Replaceable 256 or 512 GB NVMe SSD.
- Gigabit Ethernet minimum; 2.5GbE preferred.
- USB 3.2 ports.
- Automatic power-on after a power failure.
- Good Linux support.

The NVMe stores Ubuntu, Docker, application databases, configuration, Jellyfin metadata, Immich PostgreSQL, thumbnails, logs, and transcode cache. It is not intended for bulk media.

### DAS target

A TerraMaster D4-320 or equivalent:

- Four 2.5/3.5-inch SATA bays.
- USB 3.2 Gen 2.
- Separate power and active cooling.
- Linux support.
- Every disk exposed independently.
- No forced hardware RAID or proprietary disk format.

Another DAS can later connect directly to another USB port; it cannot normally be chained through the first DAS. Around eight or more disks, a direct-SATA DIY NAS may become simpler.

## Storage design

Use filesystem UUIDs and stable mount paths, not `/dev/sda` or desktop automount paths.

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
└── media-2/                  # Added when needed

/srv/pool/media/              # Optional mergerfs media view
/srv/backup/                  # Independent external backup disk
```

New long-term Linux data disks should use EXT4. Never reformat the existing NTFS disk until its data has a verified independent copy.

The existing internal 1 TB SATA HDD can eventually move into the DAS. The separate external 1 TB HDD should first be inspected and can remain independent as a backup.

When capacity is needed, add another independent disk. `mergerfs` can later provide one combined media path while leaving files on ordinary standalone filesystems.

## Planned applications

- **Jellyfin:** movies, series, users, library permissions, playback history, and Quick Sync transcoding.
- **Immich:** private phone photo/video backup and browsing.
- **Samba:** folders accessible from laptops.
- **File Browser:** administrator-only browser file management.
- **Tailscale:** encrypted remote access without public port forwarding.
- **Restic:** encrypted, versioned backups.
- **SMART monitoring:** disk health, temperatures, and self-tests.
- **Uptime/health monitoring:** container health, capacity, backup age, and external heartbeat.
- **Telegram alerts:** service, disk, capacity, and backup warnings.
- **Caddy, optionally:** friendly HTTPS service names if later needed.

Jellyfin should mount media read-only. Administrative deletion should happen through Samba, SSH, or File Browser with a trash/recycle policy where possible.

## Availability and replicas

Multiple application replicas are not currently useful:

- Jellyfin uses SQLite and does not support multiple active instances sharing its state safely.
- Immich application replicas would still depend on PostgreSQL, Valkey, original-file storage, networking, and power.
- One DAS connected to one mini PC remains a single point of failure.

Replicas only protect the application-process layer. Real high availability would also require redundant compute, replicated storage, database failover, load balancing, networking, and power. For a household server, automatic restarts, monitoring, backups, and a tested recovery process provide better value.

Kubernetes, MetalLB, and an ingress controller are therefore unnecessary. Git can still provide declarative configuration through Docker Compose.

## RAID and backup

RAID improves uptime after some disk failures; it does not protect against deletion, corruption, ransomware, enclosure failure, theft, fire, or power damage.

Start with independent disks because they are individually readable and replaceable, avoid controller lock-in, and reduce the impact of USB resets. Linux software RAID over USB is not recommended for this design. SnapRAID parity could later be considered for mostly static, replaceable media.

Use the 3-2-1 rule for photos, personal videos, documents, and application state:

- Three copies of important data.
- Two independent storage devices or types.
- One copy off-site.

Example:

```text
Primary:  Immich originals on a DAS disk
Local:    Versioned Restic snapshots on a separate external HDD
Off-site: Encrypted cloud backup or a rotated HDD stored elsewhere
```

Back up Immich originals and PostgreSQL dumps, Jellyfin configuration/watch history, Compose environment settings, secrets, Samba configuration, and monitoring rules. Caches, transcodes, incomplete downloads, and replaceable movies generally do not need backup.

Suggested checks:

- Daily application-aware backups.
- Alert if no backup succeeds for 24 hours.
- Weekly repository integrity check and SMART short test.
- Monthly SMART long test.
- Quarterly random-file restoration.
- Periodic complete Immich and Jellyfin recovery exercises.

Recovery keys belong in a password manager and a separate offline emergency copy.

## Power and networking

- Connect the mini PC to the router through Ethernet.
- Connect the DAS directly through USB.
- Protect the mini PC, DAS, and router with a 600–1000 VA UPS.
- Prefer a UPS with USB monitoring for automatic clean shutdown.
- Keep at least 15–20% free space on active filesystems.
- Use Tailscale instead of exposing service and administration ports publicly.

## Approximate future cost

Planning ranges observed in India in November 2026:

- N100/N150 mini PC, 16 GB RAM, 256/512 GB NVMe: ₹28,000–₹35,000.
- Four-bay individual-disk DAS: ₹16,000–₹22,000.
- 600–1000 VA UPS: ₹3,000–₹5,000.
- Ethernet and USB cabling: ₹1,000–₹3,000.
- Dedicated hardware subtotal before new disks: approximately ₹48,000–₹65,000.
- 2 TB CMR/NAS HDD: approximately ₹8,000–₹10,000.
- 4 TB CMR/NAS HDD: approximately ₹11,000–₹15,000.

A complete system with one 4 TB primary disk and one independent 4 TB backup was estimated at approximately ₹70,000–₹95,000. Prices must be rechecked before purchase, and the system can be built in stages.

## Implementation roadmap

### Phase 1: harden the laptop pilot

1. Inventory and independently back up irreplaceable data on both 1 TB disks.
2. Replace the USB 2 bridge with a USB 3/UASP enclosure.
3. Mount storage through stable UUID paths.
4. Keep Jellyfin and remote-download workflows working.
5. Prevent lid-close suspend and add capacity/log checks.

### Phase 2: photo backup

1. Add Immich with PostgreSQL on the SSD and originals on external storage.
2. Configure uploads, users, trash, and quotas.
3. Add versioned backup to the separate external HDD.
4. Test full photo and database restoration before deleting phone originals.

### Phase 3: dedicated hardware

1. Buy the mini PC, four-bay DAS, and UPS.
2. Install Ubuntu Server LTS, Docker, Cockpit, and Git.
3. Clone this repository and restore secrets and application state.
4. Move disks into the DAS and mount them at the documented paths.
5. Verify playback, uploads, permissions, backup, alerts, and reboot recovery.

### Phase 4: growth

1. Add larger CMR disks near 75–80% capacity.
2. Add `mergerfs` when multiple media disks need one view.
3. Add or verify off-site backup for critical personal data.
4. Consider SnapRAID for replaceable static media.
5. Reconsider a second DAS or direct-SATA NAS only when four bays are insufficient.

## Migration to Proxmox, if ever needed

Proxmox would replace the host operating system. The simplest design would be an Ubuntu Server VM running the same Docker Compose projects.

Migration would require:

1. Complete, verified application-aware backups.
2. Install Proxmox and create an Ubuntu Server VM.
3. Pass the Intel GPU through for Jellyfin hardware transcoding.
4. Pass through the USB storage controller/DAS or otherwise present its filesystems.
5. Recreate the expected stable mount paths.
6. Clone this repository.
7. Restore databases, configuration, secrets, and application state.
8. Start and verify each Compose project.

Git makes the configuration portable, but backups make databases and application state recoverable. Proxmox snapshots would not replace those backups.

## Reference documentation

- [Ubuntu Server documentation](https://documentation.ubuntu.com/server/)
- [Cockpit documentation](https://cockpit-project.org/documentation.html)
- [Jellyfin hardware selection](https://jellyfin.org/docs/general/administration/hardware-selection/)
- [Jellyfin Intel hardware acceleration](https://jellyfin.org/docs/general/post-install/transcoding/hardware-acceleration/intel/)
- [Immich requirements](https://docs.immich.app/install/requirements/)
- [Immich backup and restore](https://docs.immich.app/administration/backup-and-restore/)
- [OpenMediaVault RAID guidance](https://docs.openmediavault.org/en/latest/administration/storage/raid.html)
- [Tailscale documentation](https://tailscale.com/kb/)
