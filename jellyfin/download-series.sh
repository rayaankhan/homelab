#!/usr/bin/env bash

set -uo pipefail

library="${SERIES_LIBRARY_PATH:-/home/rayaan/movies/tv}"
staging_root="${TORRENT_STAGING_PATH:-$HOME/Downloads/torrents}"

for required_command in aria2c find mktemp mv; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
        echo "Missing command: $required_command"
        echo "Install the prerequisites with: sudo apt install aria2 tmux"
        exit 1
    fi
done

mkdir -p "$staging_root" "$library"

read -rsp "Paste series magnet URL: " magnet
echo

if [[ -z "$magnet" ]]; then
    echo "No magnet URL was pasted."
    exit 1
fi

if [[ "$magnet" != magnet:\?* ]]; then
    echo "Input is not a magnet URL."
    exit 1
fi

echo "Received a magnet URL with ${#magnet} characters."
trap 'unset magnet' EXIT

stage=$(mktemp -d "$staging_root/series.XXXXXX")

if ! aria2c --seed-time=0 --dir="$stage" "$magnet"; then
    echo "Download failed or was stopped."
    echo "Partial files remain in: $stage"
    exit 1
fi

shopt -s dotglob nullglob
downloaded_items=("$stage"/*)

if (( ${#downloaded_items[@]} == 0 )); then
    echo "Download completed but produced no files."
    echo "The empty staging folder remains at: $stage"
    exit 1
fi

for item in "${downloaded_items[@]}"; do
    destination="$library/$(basename "$item")"
    if [[ -e "$destination" ]]; then
        echo "Will not overwrite existing TV library item: $destination"
        echo "Downloaded files remain in: $stage"
        exit 1
    fi
done

if mv -- "${downloaded_items[@]}" "$library/"; then
    rmdir "$stage"
    echo "Series download completed and moved into: $library"
    echo "Jellyfin should detect it automatically."
else
    echo "Download completed, but moving failed."
    echo "Downloaded files remain in: $stage"
    exit 1
fi
