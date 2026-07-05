#!/bin/bash
MAC_ADDRESS="E4:58:BC:B6:74:EB"
DIR="$(dirname "$0")"

# Check if device is currently connected
if bluetoothctl info "$MAC_ADDRESS" | grep -q "Connected: yes"; then
    notify-send "BOSE Soundlink Max disconnected"
    bluetoothctl disconnect "$MAC_ADDRESS"
    "$DIR/audio-set-default.sh" fallback
else
    notify-send "BOSE Soundlink Max connected"
    bluetoothctl connect "$MAC_ADDRESS"
    "$DIR/audio-set-default.sh" "bluez_output.${MAC_ADDRESS//:/_}" unmute
fi
