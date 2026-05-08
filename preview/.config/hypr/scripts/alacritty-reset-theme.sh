#!/usr/bin/env bash
# alacritty-reset-theme.sh
# Reset the focused Alacritty window's foreground and background colors to
# the alacritty.toml defaults via OSC 110 / OSC 111, and clear the Hyprland
# active-border override on the same window. Counterpart to
# alacritty-randomize-theme.sh.

set -euo pipefail

active_json=$(hyprctl activewindow -j)
class=$(jq -r '.class' <<<"$active_json")
address=$(jq -r '.address' <<<"$active_json")
pid=$(jq -r '.pid' <<<"$active_json")

if [[ "$class" != "Alacritty" ]]; then
    notify-send "Alacritty theme" "Active window is not Alacritty (class=$class)"
    exit 1
fi

shell_pid=$(pgrep -P "$pid" | head -n1 || true)
if [[ -z "$shell_pid" ]]; then
    notify-send "Alacritty theme" "No shell process under Alacritty (pid=$pid)"
    exit 1
fi

tty=$(ps -o tty= -p "$shell_pid" | tr -d ' ')
if [[ -z "$tty" || "$tty" == "?" ]]; then
    notify-send "Alacritty theme" "Could not determine tty for shell pid=$shell_pid"
    exit 1
fi

# OSC 110 resets the default foreground color, OSC 111 resets the default
# background color — alacritty falls back to its alacritty.toml values.
printf '\e]110\a\e]111\a' >"/dev/$tty"

# Clear the per-window border override; -1 reverts to col.active_border.
hyprctl setprop "address:$address" activebordercolor -1 >/dev/null

notify-send "Alacritty theme" "Reset to defaults"
