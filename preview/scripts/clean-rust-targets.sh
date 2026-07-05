#!/usr/bin/env bash
#
# clean-rust-targets.sh — reclaim disk space from Rust build artifacts.
#
# Finds every Cargo project under ~/RustroverProjects and removes its
# `target/` directory (debug + release binaries, incremental cache, deps).
# Sources are untouched; the next `cargo build` simply recompiles.
#
# Usage:
#   ./clean-rust-targets.sh          # show what would be freed, then ask before deleting
#   ./clean-rust-targets.sh -y       # delete without prompting
#   ./clean-rust-targets.sh -n       # dry run: only report, never delete
#   ./clean-rust-targets.sh DIR ...  # operate on other directories instead

set -euo pipefail

ASSUME_YES=0
DRY_RUN=0
ROOTS=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -y|--yes)     ASSUME_YES=1 ;;
        -n|--dry-run) DRY_RUN=1 ;;
        -h|--help)    sed -n '2,18p' "$0"; exit 0 ;;
        -*)           echo "unknown option: $1" >&2; exit 2 ;;
        *)            ROOTS+=("$1") ;;
    esac
    shift
done

# Default search root.
if [[ ${#ROOTS[@]} -eq 0 ]]; then
    ROOTS=("$HOME/RustroverProjects")
fi

# Collect every target dir that sits next to a Cargo.toml (a real Rust project),
# so we never nuke an unrelated folder that happens to be named "target".
mapfile -d '' TARGETS < <(
    for root in "${ROOTS[@]}"; do
        [[ -d "$root" ]] || continue
        find "$root" -type d -name target -print0 2>/dev/null
    done | while IFS= read -r -d '' dir; do
        [[ -f "$(dirname "$dir")/Cargo.toml" ]] && printf '%s\0' "$dir"
    done
)

if [[ ${#TARGETS[@]} -eq 0 ]]; then
    echo "No Rust target/ directories found."
    exit 0
fi

echo "Found ${#TARGETS[@]} Rust target directories:"
echo
total_kb=0
for dir in "${TARGETS[@]}"; do
    size_kb=$(du -sk "$dir" 2>/dev/null | cut -f1)
    total_kb=$((total_kb + size_kb))
    printf '  %8s  %s\n' "$(du -sh "$dir" 2>/dev/null | cut -f1)" "$dir"
done
echo
printf 'Total reclaimable: %s\n' "$(numfmt --to=iec --from-unit=1024 "$total_kb" 2>/dev/null || echo "${total_kb} KB")"

if [[ $DRY_RUN -eq 1 ]]; then
    echo "(dry run — nothing deleted)"
    exit 0
fi

if [[ $ASSUME_YES -ne 1 ]]; then
    echo
    read -r -p "Delete all of these? [y/N] " reply
    [[ "$reply" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
fi

for dir in "${TARGETS[@]}"; do
    echo "removing $dir"
    rm -rf "$dir"
done
echo "Done."
