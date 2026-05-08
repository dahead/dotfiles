#!/usr/bin/env bash
# deploy.sh
# Copy everything under preview/ into $HOME, mirroring directory structure.
# Files outside preview/ are not touched. Existing files are overwritten.

set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
preview_dir="$repo_root/preview"

if [[ ! -d "$preview_dir" ]]; then
    echo "preview directory not found: $preview_dir" >&2
    exit 1
fi

count=0
while IFS= read -r -d '' src; do
    rel="${src#"$preview_dir/"}"
    dst="$HOME/$rel"
    mkdir -p "$(dirname "$dst")"
    cp -p "$src" "$dst"
    [[ "$src" == *.sh ]] && chmod +x "$dst"
    echo "deployed: $rel"
    count=$((count + 1))
done < <(find "$preview_dir" -type f -print0)

echo "deployed $count file(s) from $preview_dir to $HOME"
