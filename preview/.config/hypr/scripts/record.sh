#!/usr/bin/env bash
# record.sh
# Toggle screen recording of an area selected via slurp.
# Output: ~/Videos/Captures/<YYYY-MM-DD_HH-MM-SS>.mp4
# Re-running while a recording is active stops it cleanly (SIGINT to wf-recorder),
# then notifies with the file path and copies the path to the clipboard.

set -euo pipefail

captures_dir="$HOME/Videos/Captures"
mkdir -p "$captures_dir"

if pgrep -x wf-recorder >/dev/null; then
    pkill -SIGINT wf-recorder
    # let wf-recorder finalize the file
    sleep 0.5
    last_file=$(ls -1t "$captures_dir"/*.mp4 2>/dev/null | head -n1 || true)
    if [[ -n "$last_file" ]]; then
        size=$(du -h "$last_file" | cut -f1)
        printf '%s' "$last_file" | wl-copy
        notify-send "Recording stopped" "$(basename "$last_file") · $size · path copied"
    else
        notify-send "Recording stopped"
    fi
    exit 0
fi

geometry=$(slurp) || { notify-send "Recording cancelled"; exit 1; }
filename="$(date +'%Y-%m-%d_%H-%M-%S').mp4"
output="$captures_dir/$filename"

notify-send "Recording started" "$geometry → $filename"
exec wf-recorder -g "$geometry" -f "$output"
