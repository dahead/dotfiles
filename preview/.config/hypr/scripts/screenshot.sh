#!/usr/bin/env bash
# screenshot.sh
# Capture a full-screen screenshot with grim.
# Output: ~/Pictures/Screenshots/<YYYY-MM-DD_HH-MM-SS>_grim.png
# Notifies with the file name and copies the path to the clipboard.

set -euo pipefail

shots_dir="$HOME/Pictures/Screenshots"
mkdir -p "$shots_dir"

filename="$(date +'%Y-%m-%d_%H-%M-%S')_grim.png"
output="$shots_dir/$filename"

grim "$output"
printf '%s' "$output" | wl-copy
notify-send "Screenshot saved" "$filename · path copied"
