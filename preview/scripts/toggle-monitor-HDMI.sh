#!/usr/bin/env bash
set -euo pipefail

# Toggle HDMI-A-1 on/off as a Hyprland monitor (not just dpms).
# Disabling moves its workspaces (6-10) to DP-1; re-enabling moves them back
# via the persistent workspace rules in the per-machine ~/.config/hypr/monitors.lua.

MON="HDMI-A-1"
MODE="2560x1440@144,2560x0,1.00"

# `hyprctl monitors` lists only enabled monitors
active=$(hyprctl monitors)
if [[ $active == *"Monitor $MON"* ]]; then
    hyprctl keyword monitor "$MON, disable"
    notify-send "HDMI monitor disabled" "Workspaces 6-10 moved to DP-1"
else
    hyprctl keyword monitor "$MON, $MODE"
    notify-send "HDMI monitor enabled" "Workspaces 6-10 moved back"
fi
