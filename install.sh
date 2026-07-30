#!/usr/bin/env bash
# install.sh — first-time setup for this dotfiles repo.
#
# Usage:
#   git clone https://codeberg.org/dahead/dotfiles.git
#   cd dotfiles
#   ./install.sh
#
# What it does:
#   1. Creates target directories under $HOME that scripts/configs expect.
#   2. Copies every file under preview/ to its corresponding location in $HOME
#      by invoking scripts/deploy.sh.
#
# It does NOT install pacman packages. The required package list is in
# README.md — install those first if you are on a fresh Arch system.

set -euo pipefail

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

echo ">> creating target directories"
mkdir -p "$HOME/Videos/Captures"
mkdir -p "$HOME/Pictures/Screenshots"
mkdir -p "$HOME/Wallpaper"
mkdir -p "$HOME/scripts"

echo ">> deploying configs from preview/"
"$repo_root/scripts/deploy.sh"

cat <<'EOF'

>> done.

next steps:
  1. install required packages if you have not already — see README.md
  2. reload Hyprland to pick up new keybindings: hyprctl reload
     if this session came up on the old hyprland.conf, plain reload will not
     switch to hyprland.lua — the config provider is resolved at startup.
     use: hyprctl reload full-reset
     check with: hyprctl systeminfo | grep configProvider
  3. log out and back in if shell-level configs changed
EOF
