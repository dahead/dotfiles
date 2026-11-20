#!/bin/bash
# Waybar custom module: status of ONE Bluetooth controller (adapter).
#
# Usage:
#   bt-adapter.sh <controller-mac> <label>            -> prints waybar JSON
#   bt-adapter.sh <controller-mac> <label> --toggle   -> toggle this adapter's power
#
# This host has two BT controllers (see project memory bose-headset-sco-remmina):
#   84:9E:56:C6:14:DA  "MediaTek"  MT7922 0e8d:0616 / onboard - preferred (USB2, stable link)
#   00:A7:50:70:91:B5  "Dongle"    USB 33fa:0010          - external, flaky (re-enumerates); only
#                                                            present when the dongle is plugged in
#
# If the controller is not present at all (e.g. dongle unplugged), the module emits empty text
# so waybar hides it entirely — it only shows while the adapter actually exists.
#
# Output classes for CSS: "connected" | "on" | "off".

# bluetoothctl fed from a pipe runs in interactive mode: readline reads
# $HOME/.cache/.bluetoothctl_history at start and rewrites the whole file on
# exit. Two waybar modules call this script every 5 s, so that file grew to
# 20 MB and the rewrites cost ~8 MB/s of writes to the system disk. Pointing
# HOME at a path that does not exist keeps readline from finding or creating a
# history file at all; the command output is unchanged.
bt() { HOME=/nonexistent bluetoothctl "$@"; }

MAC="${1:?controller mac required}"
LABEL="${2:-BT}"
ACTION="${3:-status}"

ICON="$(printf '')"   # nf-fa-bluetooth

# --- toggle this controller's power and exit ---
if [[ "$ACTION" == "--toggle" ]]; then
    if bt show "$MAC" 2>/dev/null | grep -q "Powered: yes"; then
        printf 'select %s\npower off\n' "$MAC" | bt >/dev/null 2>&1
    else
        printf 'select %s\npower on\n' "$MAC" | bt >/dev/null 2>&1
    fi
    exit 0
fi

info="$(bt show "$MAC" 2>/dev/null)"

# Controller not present at all (e.g. dongle unplugged) -> emit empty text so
# waybar hides the whole module. A present controller always has a "Powered:" line;
# an absent one prints "Controller <mac> not available" (no "Powered:").
if ! grep -q "Powered:" <<<"$info"; then
    printf '{"text":""}\n'
    exit 0
fi

# Controller present but powered off
if ! grep -q "Powered: yes" <<<"$info"; then
    printf '{"text":"%s %s","tooltip":"%s  (%s)\\nPowered: off — right-click to enable","class":"off"}\n' \
        "$ICON" "$LABEL" "$LABEL" "$MAC"
    exit 0
fi

# Connected devices on THIS controller
conn="$( { printf 'select %s\ndevices Connected\n' "$MAC"; sleep 0.2; } \
    | bt 2>/dev/null \
    | sed -E 's/\x1b\[[0-9;]*m//g' \
    | grep -oE 'Device ([0-9A-F]{2}:){5}[0-9A-F]{2} .*' \
    | sed -E 's/^Device [0-9A-F:]{17} //' \
    | sort -u )"

if [[ -n "$conn" ]]; then
    count="$(grep -c . <<<"$conn")"
    first="$(head -n1 <<<"$conn")"
    text="$ICON ${first:0:16}"
    (( count > 1 )) && text="$text +$((count-1))"
    devlist="$(sed 's/^/• /' <<<"$conn" | sed ':a;N;$!ba;s/\n/\\n/g')"
    printf '{"text":"%s","tooltip":"%s  (%s)\\nConnected:\\n%s","class":"connected"}\n' \
        "$text" "$LABEL" "$MAC" "$devlist"
else
    printf '{"text":"%s %s","tooltip":"%s  (%s)\\nPowered: on, no device connected","class":"on"}\n' \
        "$ICON" "$LABEL" "$LABEL" "$MAC"
fi
