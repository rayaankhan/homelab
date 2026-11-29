# Homelab Decision Log

This document records the options considered, the current decision, why it was made, and what could cause it to change. It explains the reasoning behind the chosen design in [`future-plan.md`](future-plan.md).

These are current decisions, not permanent restrictions. They should be revisited when requirements change or practical testing proves an assumption wrong.

## Operating system and management

### Options considered

- Ubuntu Server LTS with Cockpit.
- Debian.
- OpenMediaVault.
- TrueNAS SCALE.
- Unraid.
- Proxmox.
- CasaOS.

### Current decision

Use **Ubuntu Server LTS with Cockpit** on the future mini PC.

Ubuntu Server provides the standard Linux and Docker environment. Cockpit provides a browser dashboard for system health, storage, services, logs, updates, and terminal access. Permanent configuration remains in Git rather than being created only through Cockpit.

### Why

- Our primary workload is a group of Docker Compose applications, not a storage appliance alone.
- Ubuntu has broad hardware support and extensive Jellyfin, Immich, Docker, and troubleshooting documentation.
- The Compose setup already developed on the Ubuntu laptop remains portable.
- We currently have no workload requiring separate virtual machines.
- Cockpit lets us test whether a lightweight dashboard is sufficient before adopting a more opinionated platform.

### Why the other options were not selected

- **Debian:** capable and lean, but Ubuntu is currently easier for our hardware and application guidance.
- **OpenMediaVault:** excellent storage-first web management, but this project also runs many applications. Mixing UI-owned OMV configuration with Git-managed Compose would make the source of truth less clear.
- **TrueNAS SCALE:** most compelling for ZFS pools on direct-SATA hardware, not independently mounted disks in a USB DAS.
- **Unraid:** polished and flexible with mixed-size disks, but paid and not ideal for a USB parity array.
- **Proxmox:** useful for a VM lab or several isolated operating systems, neither of which is currently needed.
- **CasaOS:** friendly application UI, but it is not a complete storage, backup, and recovery design.

### Reconsider when

- We need several isolated operating systems or a real VM lab: evaluate Proxmox.
- Storage administration becomes the dominant need and Git reproducibility matters less: reevaluate OpenMediaVault.
- We build a direct-SATA server and deliberately want ZFS: reevaluate TrueNAS SCALE.

## Configuration management

### Options considered

- Configure everything manually through dashboards.
- Maintain shell notes without declarative files.
- Use Git as the source of truth.
- Use Kubernetes manifests and GitOps tooling.

### Current decision

Use **Git as the source of truth with Docker Compose**.

Git contains Compose files, pinned versions, scripts, mount and service definitions, `.env.example` files, monitoring rules, and recovery instructions. Secrets, media, databases, backups, and live application state stay outside Git.

### Why

- A new server can be rebuilt from a documented, versioned recipe.
- Changes can be reviewed and reversed.
- Docker Compose is sufficient for one server and is easier to understand and recover than Kubernetes.
- The repository can later deploy into an Ubuntu VM if we adopt Proxmox.

### Reconsider when

Consider more advanced configuration management only when several servers must be kept consistent. Even then, evaluate Ansible before Kubernetes because host configuration and application orchestration are different problems.

## Containers, virtual machines, and Kubernetes

### Options considered

- Docker Compose directly on Ubuntu.
- Docker inside an Ubuntu VM on Proxmox.
- Kubernetes with deployments, services, MetalLB, and an ingress controller.

### Current decision

Run **Docker Compose directly on Ubuntu Server**.

### Why

- One physical server does not gain meaningful hardware availability from virtualizing its applications.
- We do not need different operating systems or strong VM-level isolation.
- Kubernetes would add control-plane, networking, storage, and recovery complexity without solving the single-server and single-storage failure points.
- MetalLB is specifically for providing `LoadBalancer` addresses in bare-metal Kubernetes; without Kubernetes it has no role.
- A reverse proxy can later provide HTTPS and friendly names without introducing a cluster.

### Reconsider when

- Use Proxmox when genuine VM workloads appear.
- Evaluate Kubernetes only for a multi-node learning lab or when applications actually require orchestration across several machines—not merely because containers are being used.

## Application replicas and high availability

### Options considered

- One instance of each service with automatic restart.
- Multiple Jellyfin or Immich replicas behind a load balancer.
- Full multi-node high availability.

### Current decision

Use **one instance of each application**, health checks, automatic restart, monitoring, backups, and a tested recovery procedure.

### Why

- One DAS, one mini PC, one router, and one power source remain shared failure points.
- Jellyfin uses SQLite and cannot safely run multiple active instances against shared application state.
- Immich replicas would still depend on PostgreSQL, Valkey, original-file storage, networking, and power.
- Replicas protect only the application-process layer; they do not make data durable.
- Household usage does not require horizontal scaling.

### Reconsider when

High availability is justified only if downtime has a measurable cost and we are willing to add redundant compute, replicated storage, database failover, networking, power, and load balancing.

## Server hardware

### Options considered

- Continue using the existing laptop.
- Raspberry Pi.
- Low-power Intel mini PC.
- High-end Core Ultra mini PC.
- Direct-SATA DIY NAS/server.

### Current decision

Use the **laptop as the pilot**, then migrate to a **low-power Intel N100/N150-class mini PC** with 16 GB RAM, replaceable NVMe, Intel Quick Sync, Ethernet, and USB 3.2.

### Why

- The laptop lets us validate software and workflows without buying the final system.
- N100/N150-class hardware is sufficient for the planned containers and offers efficient Quick Sync video transcoding.
- A Raspberry Pi adds another machine while providing weaker media transcoding and photo-processing performance.
- A high-end Core Ultra system costs substantially more without benefiting the expected workload.
- A direct-SATA server is larger and more complex than currently required.

### Reconsider when

- Choose stronger Intel hardware if measured CPU, memory, or transcoding demand exceeds the low-power system.
- Consider a direct-SATA server when the storage design grows beyond roughly one or two four-bay DAS units.

## Application-state storage

### Options considered

- Put everything on HDDs.
- Put databases, metadata, and caches on the mini-PC NVMe.
- Store bulk media and personal originals on the NVMe.

### Current decision

Keep **the OS, Docker, databases, metadata, thumbnails, logs, and configuration on NVMe**. Keep **movies, series, photos, videos, and documents on HDD storage**.

### Why

- Databases and metadata benefit from NVMe latency.
- Bulk data does not justify expensive NVMe capacity.
- Separating application state from bulk data makes storage expansion clearer.
- Both layers remain recoverable through backups and documented mount paths.

## Bulk-storage enclosure

### Options considered

- Individual USB enclosures.
- Four-bay USB DAS.
- NVMe DAS.
- Network NAS appliance.
- Direct-SATA DIY server.

### Current decision

Start with the new **USB 3/UASP enclosure** for the existing 2.5-inch HDD. For dedicated hardware, use a **powered four-bay DAS that exposes every SATA disk independently**.

### Why

- It is modular and lets disks be added only when needed.
- SATA HDD speed is sufficient for several media streams and ordinary photo backup.
- NVMe DAS capacity is unnecessarily expensive, and Gigabit Ethernet would cap throughput near that of one HDD.
- A prebuilt NAS duplicates compute because the mini PC is already the application server.
- Independent disks avoid hardware RAID-controller lock-in.

### Reconsider when

Move toward direct SATA when there are enough disks that multiple USB enclosures, cables, and power supplies become harder to manage than one larger server chassis.

## Filesystems, mounts, and pooling

### Options considered

- Continue using NTFS for all disks.
- EXT4 for long-term Linux disks.
- Address disks by `/dev/sdX`.
- Mount disks by UUID at stable paths.
- Combine disks immediately with RAID or `mergerfs`.

### Current decision

Use **EXT4 for new long-term Linux data disks**, mounted by **filesystem UUID** under stable `/srv/...` paths. Keep disks independent initially. Add `mergerfs` only when several media disks need one combined view.

### Why

- EXT4 has mature Linux permissions and recovery tools.
- `/dev/sdX` names can change after reboots or reconnection.
- Stable paths keep Compose configuration portable.
- `mergerfs` can present one path without striping files across disks.

The existing NTFS disk must not be reformatted until all important data has a verified independent copy.

## RAID, parity, and backups

### Options considered

- Hardware RAID in the DAS.
- Linux software RAID over USB.
- Independent disks.
- SnapRAID for mostly static media.
- Separate versioned backups.

### Current decision

Start with **independent disks and separate backups**. Do not use hardware RAID or Linux software RAID over the USB DAS. Consider SnapRAID later only for replaceable, mostly static media.

### Why

- RAID improves availability but does not protect against deletion, corruption, ransomware, theft, fire, or enclosure failure.
- USB resets and shared enclosure components can affect several array members together.
- Independent filesystems remain individually readable and are easier to expand gradually.
- Personal photos and documents need versioned backup more than uninterrupted availability.

Use the 3-2-1 approach for irreplaceable data: primary data, a versioned backup on an independent local drive, and an encrypted cloud or rotated off-site copy.

### Reconsider when

Add parity or RAID only when uptime requirements justify it, after backups and restoration tests are already reliable.

## Remote access

### Options considered

- Router port forwarding and a publicly reachable IP.
- Tailscale.
- NetBird Cloud.
- Self-hosted NetBird.
- Self-hosted Headscale for Tailscale-compatible clients.

### Current decision

Continue using **Tailscale**.

### Why

- It already works for Jellyfin and SSH.
- It provides encrypted device-to-device connectivity without exposing Jellyfin or SSH directly to the internet.
- Device sharing and access controls are sufficient for the current household setup.
- NetBird Cloud would provide a similar hosted coordination model without solving a current problem.
- Self-hosting NetBird or Headscale adds a public coordination service, domain, TLS, updates, monitoring, backups, and relay/connectivity concerns.

Tailscale's coordination service helps devices authenticate and discover connection details. Media normally travels directly between devices when networking permits; the coordination service does not ordinarily carry the stream.

### Reconsider when

Evaluate NetBird or Headscale when control-plane self-hosting becomes an explicit goal and we are prepared to operate that infrastructure independently of the home server.

## Local networking

### Options considered

- Wi-Fi for the server.
- Ethernet for the server and USB for storage.
- Publicly expose application ports.
- Use an internal reverse proxy.

### Current decision

Connect the future mini PC to the router through **Ethernet** and the DAS through a **direct USB 3.2 connection**. Keep administration and applications private through Tailscale.

Do not expose Jellyfin, Immich, SSH, Cockpit, or file-management ports directly to the public internet.

### Reconsider when

Add Caddy or another simple reverse proxy if friendly internal names and HTTPS become useful. It would organize access, not provide high availability by itself.

## Media management and deletion

### Options considered

- Give Jellyfin write access to the media library.
- Keep Jellyfin media read-only.
- Delete files administratively through SSH, Samba, or a file-management UI.

### Current decision

Mount media **read-only in Jellyfin**. Administrators manage files through SSH, Samba, or File Browser with trash/recycle protection where practical.

### Why

- Streaming users should not be able to delete the underlying library accidentally.
- Application permissions remain separate from filesystem administration.
- Another media application can safely read the same library later.

Immich will manage photo deletion through its own trash and retention workflow. Phone upload is treated as backup ingestion, not two-way synchronization.

## Photo management

### Options considered

- Store photos only as ordinary file shares.
- Use Immich for phone backup and browsing.
- Treat the phone as the only primary copy.

### Current decision

Plan to use **Immich**, but only after the HDD migration and backup foundation are reliable.

Immich originals live on HDD storage; PostgreSQL and application state live on NVMe. Both the originals and matching database dumps must be backed up and restored together.

### Why

- Immich provides phone uploads, accounts, albums, search, and browsing.
- A successful upload allows the server to become a protected copy, but deleting phone originals is safe only after backup and restore tests.

## Monitoring and recovery

### Options considered

- Check services manually.
- Add service, storage, SMART, and backup monitoring.
- Depend only on alerts generated by the server itself.

### Current decision

Add health checks, SMART checks, free-space monitoring, backup-age checks, Telegram alerts, and an **external missed-heartbeat monitor**.

### Why

- A powered-off or disconnected server cannot send its own failure alert.
- Disk degradation and backup failures should be detected before recovery is needed.
- Recovery tests verify backups in a way that successful-job notifications cannot.

## Power protection

### Options considered

- No power protection.
- Surge protection only.
- A UPS covering the mini PC, DAS, and router.

### Current decision

Add a **600–1000 VA UPS**, preferably with USB monitoring and automatic clean shutdown, when moving to dedicated hardware.

### Why

- The mini PC, storage, and router must all remain powered for the service to function.
- Clean shutdown reduces filesystem and database risk during longer outages.

## Current overall outcome

The chosen direction is:

1. Prove and harden the setup on the existing Ubuntu laptop.
2. Use Git-managed Docker Compose as the reproducible configuration.
3. Move media to stable, independently mounted HDD storage.
4. Add monitoring and tested backups before adding irreplaceable photo storage.
5. Add Immich only after the storage and backup foundation is safe.
6. Eventually migrate the same design to an N100/N150-class mini PC running Ubuntu Server LTS with Cockpit.
7. Use a four-bay individual-disk DAS, Ethernet, Tailscale, and a UPS.
8. Add complexity such as pooling, parity, VMs, or another remote-access control plane only when a demonstrated requirement justifies it.
