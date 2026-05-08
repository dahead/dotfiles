#!/usr/bin/env bash
# alacritty-randomize-theme.sh
# Randomize the focused Alacritty window's background and foreground colors
# via OSC 10/11 escape sequences, and tint its Hyprland active border with
# the new background color.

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

bg_r=$((RANDOM % 0x41))
bg_g=$((RANDOM % 0x41))
bg_b=$((RANDOM % 0x41))
fg_r=$((RANDOM % 0x40 + 0xc0))
fg_g=$((RANDOM % 0x40 + 0xc0))
fg_b=$((RANDOM % 0x40 + 0xc0))

bg_hex=$(printf '%02x%02x%02x' "$bg_r" "$bg_g" "$bg_b")
fg_hex=$(printf '%02x%02x%02x' "$fg_r" "$fg_g" "$fg_b")

printf '\e]11;#%s\a\e]10;#%s\a' "$bg_hex" "$fg_hex" >"/dev/$tty"

hyprctl setprop "address:$address" activebordercolor "0xff${bg_hex}" >/dev/null

notify-send "Alacritty theme" "bg #$bg_hex  fg #$fg_hex"
