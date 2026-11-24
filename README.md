# Homelab

Each home service lives in its own folder. The folder holds that service's Compose file, settings example, and README. The video files and the live server data stay on the machine, outside git.

| Folder | Service | What it does |
|---|---|---|
| [`jellyfin/`](jellyfin/README.md) | Jellyfin | Stream the local show library to the TV and phone on the home network |

To add another service later, add a new folder with the same shape: `compose.yaml`, `.env.example`, and `README.md`.
