#!/usr/bin/env bash

set -uo pipefail

library="${MOVIE_LIBRARY_PATH:-/home/rayaan/movies/movies}"
staging_root="${TELEGRAM_STAGING_PATH:-$HOME/Downloads/telegram}"
tdl_session="${TDL_SESSION_PATH:-$HOME/.tdl/data/default}"

for required_command in find mktemp mv tdl; do
    if ! command -v "$required_command" >/dev/null 2>&1; then
        echo "Missing command: $required_command"
        echo "Install tdl from: https://docs.iyear.me/tdl/getting-started/installation/"
        exit 1
    fi
done

if [[ ! -s "$tdl_session" ]]; then
    echo "Telegram login is required once on this laptop."
    echo "Follow the prompts below; future downloads will reuse this session."
    if ! tdl login -T code; then
        echo "Telegram login failed."
        exit 1
    fi
fi

mkdir -p "$staging_root" "$library"

read -rp "Paste Telegram message URL: " telegram_url

if [[ -z "$telegram_url" ]]; then
    echo "No Telegram URL was pasted."
    exit 1
fi

if [[ "$telegram_url" != https://t.me/* ]]; then
    echo "Input must be a Telegram message URL beginning with https://t.me/."
    exit 1
fi

trap 'unset telegram_url' EXIT
stage=$(mktemp -d "$staging_root/movie.XXXXXX")
name_template='{{ if .FileName }}{{ filenamify .FileName }}{{ else }}telegram_{{ .MessageID }}{{ end }}'

if ! tdl dl \
    --url "$telegram_url" \
    --dir "$stage" \
    --template "$name_template"; then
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
        echo "Will not overwrite existing library item: $destination"
        echo "Downloaded files remain in: $stage"
        exit 1
    fi
done

if mv -- "${downloaded_items[@]}" "$library/"; then
    rmdir "$stage"
    echo "Download completed and moved into: $library"
    echo "Jellyfin should detect it automatically."
else
    echo "Download completed, but moving failed."
    echo "Downloaded files remain in: $stage"
    exit 1
fi
