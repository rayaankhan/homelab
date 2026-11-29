# Current Hardware Inventory

This document records hardware already owned or purchased for the homelab. It separates verified hardware from untested equipment and future ideas.

Last verified: 29 November 2026.

## Active server

### Lenovo IdeaPad 3 14ITL6

Current role:

- Ubuntu host.
- Docker and Jellyfin server.
- Tailscale endpoint.
- SSH server.
- Download machine.

Verified specifications:

- Manufacturer: Lenovo.
- Product: IdeaPad 3 14ITL6.
- Machine type: `82H7`.
- CPU: Intel Core i3-1115G4, 11th generation.
- CPU topology: 2 cores / 4 threads.
- Maximum CPU frequency: 4.1 GHz.
- Integrated GPU: Intel Tiger Lake UHD Graphics G4.
- Hardware video support: Intel Quick Sync, including a newer media engine than 8th/9th-generation UHD 630.
- Memory visible to Linux: approximately 10 GiB usable; likely 12 GB physically installed, pending confirmation from firmware or DIMM inspection.
- System drive: Western Digital/SanDisk PC SN530 256 GB NVMe, model `SDBPMPZ-256G-1101`.
- Root filesystem: EXT4.
- Wi-Fi: Realtek RTL8822CE, Wi-Fi 5/802.11ac.
- Bluetooth: Realtek.
- USB controller: USB 3.2 with host buses reporting up to 10 Gbit/s.
- Operating system at verification: Ubuntu 26.04.1 LTS.
- Kernel at verification: Linux `7.0.0-44-generic`.

No Ethernet controller was detected, so the laptop currently connects through Wi-Fi.

### Current condition

- The cooling fan appears mechanically jammed or defective.
- CPU temperatures were previously approximately 52–55°C under light activity.
- Linux does not expose fan RPM for this Lenovo model.
- A compatible replacement fan has been purchased but is not yet recorded as installed or tested.
- The laptop battery can temporarily power the laptop and a low-power USB disk during an outage, but it cannot power the home router or a separately powered DAS.

## Primary media disk

### Seagate/Samsung ST1000LM024 HN-M101MBB

- Type: 2.5-inch SATA mechanical HDD.
- Nominal capacity: 1 TB.
- Usable capacity: approximately 931.5 GiB.
- Filesystem: NTFS.
- Intended role: current movies and series storage; personal-data layout is not yet finalized.
- Previous USB bridge: Initio `INIC-1618L`.
- Previous bridge speed: USB 2.0.
- Measured sequential read speed through old bridge: approximately 43–44 MB/s.
- Previous free space: approximately 660 GB.
- SMART status when inspected: healthy.
- Previous self-test status: completed successfully.
- Recorded power-on time: approximately 9,263 hours.
- Recorded temperature: approximately 32°C.
- Recorded bad/failing sectors: none.

The disk was not connected during the 29 November 2026 live inventory. It must be rechecked after installing the new enclosure.

## Purchased upgrades

### Cablet USB-C SATA enclosure

- Product: Cablet 2.5-inch SATA Type-C 3.1 HDD/SSD external enclosure.
- ASIN: `B0F9SYKWFZ`.
- Product link: [Amazon India](https://www.amazon.in/dp/B0F9SYKWFZ).
- Supports: 2.5-inch SATA I/II/III drives, 7 mm and 9.5 mm thickness.
- Advertised capacity: up to 6 TB.
- Advertised protocol: UASP.
- Advertised interface speed: up to 6 Gbit/s on the SATA side.
- Included according to listing: enclosure, USB-A-to-USB-C connection, and USB-C adapter.
- Intended role: replace the current USB 2.0 bridge for the 1 TB SATA HDD.
- Status: purchased; installation and performance not yet verified.

The advertised 6 Gbit/s figure is not the expected HDD speed. The existing mechanical disk will likely reach approximately 80–110 MB/s if the enclosure negotiates USB 3 and UASP correctly.

After installation, verify with:

```bash
lsusb
lsusb -t
lsblk -o NAME,SIZE,MODEL,TRAN,FSTYPE,MOUNTPOINTS
```

The preferred `lsusb -t` result is a 5000M or faster connection using `Driver=uas`. A `480M` connection or `usb-storage` driver indicates that the expected path is not fully active.

### Sanj8 replacement cooling fan

- Product: Sanj8 replacement CPU cooling fan.
- ASIN: `B0DLNMZWMK`.
- Product link: [Amazon India](https://www.amazon.in/dp/B0DLNMZWMK).
- Advertised compatibility: Lenovo IdeaPad 3 14ITL6 and related V14/V15/S14 G2 models.
- Connector: 4-pin.
- Electrical rating: 5 V DC, 3 W.
- Listing part numbers: `5F10S13947`, `5F10S14005`, `FNBP`, `DFS5K22115572N`, `DC28000GAF0`, and `FCC2`.
- Installation: plug-in replacement; no soldering advertised.
- Status: purchased; physical fit, part-number match, installation, and operation not yet verified.

Before installation:

1. Shut the laptop down and disconnect the charger.
2. Disconnect the internal battery before touching the fan connector.
3. Compare the old fan's connector, cable routing, screw positions, dimensions, voltage, and part number.
4. Do not force a mismatched connector.
5. Keep all screws mapped to their original positions.
6. Replace thermal paste only if the heatsink must be removed.

After installation, verify temperatures, airflow, noise, and stability under a controlled load.

## Other owned storage

### Separate Seagate external 1 TB HDD

- Capacity: 1 TB nominal.
- Current intended role: independent versioned backup of photos, personal videos, documents, and application configuration.
- Exact model: not yet recorded.
- Filesystem: not yet recorded.
- SMART condition: not yet inspected.
- Interface/bridge speed: not yet inspected.
- Current usage: not part of the active server.

Do not make this the only copy of personal data. Its usable capacity must exceed the protected data plus backup history.

## Other owned computer

### Lenovo ThinkPad X230

- Current working condition: unknown.
- Drop history: previously dropped onto the floor.
- Estimated RAM: 4–8 GB, unverified.
- Estimated internal drive: 256 GB HDD or SSD, unverified.
- Potential role: no-cost pilot server or backup compute machine.
- Current usage: not part of the homelab.

Before relying on it, verify:

- Exact CPU, RAM, and drive type.
- Battery condition and swelling.
- Drive SMART health.
- Memory stability.
- Cooling and CPU temperatures.
- Ethernet and USB 3 ports.
- Stability under sustained load.

## Networking and client hardware

### Home router

- Provides the home LAN and internet connection.
- Used by Jellyfin clients and Tailscale.
- Exact manufacturer/model: not documented.
- Ethernet speed, Wi-Fi generation, and UPS coverage: not documented.

### Client devices

- Android phone running Jellyfin and Termux.
- Other laptop(s), including a Windows laptop, used as Jellyfin/Tailscale clients.
- Exact client models are not currently relevant to server capacity and have not been inventoried.

## Not owned yet

The following belong to the future plan, not the current inventory:

- Dedicated Intel mini PC or newer ThinkCentre.
- Four-bay DAS.
- UPS for the server, storage, and router.
- Additional large-capacity primary and backup HDDs.
- Wired Ethernet adapter or dedicated Ethernet server connection.

See [`future-plan.md`](future-plan.md) for the chosen target architecture and [`decision-log.md`](decision-log.md) for the alternatives considered.
