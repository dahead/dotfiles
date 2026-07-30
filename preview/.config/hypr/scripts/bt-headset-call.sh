#!/usr/bin/env bash
#
# bt-headset-call.sh — prepare / repair / restore the Bose QC Ultra 2 HP headset
# around Teams (or any) voice calls, especially inside Remmina RDP sessions.
#
# Background: the MediaTek mt7921 Bluetooth adapter (0e8d:0616) produces
# "corrupted SCO packet" floods when the headset switches to HFP for the
# microphone, collapsing the Bluetooth audio transport and freezing
# Remmina/FreeRDP. The permanent WirePlumber drop-in
# (~/.config/wireplumber/wireplumber.conf.d/50-bose-hfp.conf) forces the stabler
# CVSD codec; this script warms up the HFP profile *before* a call so no
# disruptive profile switch happens mid-call, verifies the SCO link, and repairs
# it if needed.
#
# Bind to Hyprland hotkeys, e.g.:
#   bind = $mod SHIFT, F9,  exec, ~/Projects/common/bt-headset-call.sh prep
#   bind = $mod SHIFT, F10, exec, ~/Projects/common/bt-headset-call.sh restore
#
# Usage: bt-headset-call.sh {prep|restore|status}

set -uo pipefail

# --- Configuration ----------------------------------------------------------
MAC="E4:58:BC:BF:AE:FE"                 # Bose QC Ultra 2 HP
MAC_UNDERSCORE="${MAC//:/_}"
CARD="bluez_card.${MAC_UNDERSCORE}"
# NOTE: PipeWire names the card/output with underscores (bluez_output.E4_58_...)
# but the HFP mic *input* with colons (bluez_input.E4:58:...). Match either form,
# else source_present() always fails -> false "Mic: no" -> needless repair loop.
SOURCE_RE="bluez_input\.(${MAC}|${MAC_UNDERSCORE})"
AUTOSWITCH_KEY="bluetooth.autoswitch-to-headset-profile"
WAIT_SECS=8                              # max seconds to wait for card/source
REPAIR_RETRIES=2                         # reconnect attempts on a bad SCO link

# --- Helpers ----------------------------------------------------------------
have() { command -v "$1" >/dev/null 2>&1; }

notify() {
    # notify <urgency> <title> <body>
    local urgency="$1" title="$2" body="$3"
    echo "[$title] $body"
    if have notify-send; then
        notify-send -u "$urgency" -a "Headset" "$title" "$body" || true
    fi
}

require_tools() {
    local missing=()
    for t in bluetoothctl pactl; do
        have "$t" || missing+=("$t")
    done
    if ((${#missing[@]})); then
        notify critical "Headset" "Missing tools: ${missing[*]}"
        exit 1
    fi
}

is_connected() {
    bluetoothctl info "$MAC" 2>/dev/null | grep -q "Connected: yes"
}

card_present() {
    pactl list short cards 2>/dev/null | grep -q "$CARD"
}

source_present() {
    pactl list short sources 2>/dev/null | grep -qE "$SOURCE_RE"
}

# Pick the first available card profile whose name matches a regex, preferring
# the earliest match. Prints the profile id, or nothing if none available.
pick_profile() {
    local pattern="$1"
    pactl list cards 2>/dev/null \
        | awk -v card="Name: $CARD" '
            $0 ~ card {inblock=1}
            inblock && /^\tProfiles:/ {inprof=1; next}
            inprof && /^\t[A-Za-z]/ && !/^\t\t/ {inprof=0}
            inprof && /^\t\t/ {print}
          ' \
        | grep -iE "$pattern" \
        | grep -iv "available: no" \
        | sed -E 's/^\s*([^:]+):.*/\1/' \
        | head -n1
}

active_profile() {
    pactl list cards 2>/dev/null \
        | awk -v card="Name: $CARD" '
            $0 ~ card {inblock=1}
            inblock && /Active Profile:/ {print $3; exit}'
}

set_profile() {
    local prof="$1"
    [ -n "$prof" ] || return 1
    pactl set-card-profile "$CARD" "$prof" 2>/dev/null
}

set_autoswitch() {
    # $1 = true|false ; best-effort, ignore if wpctl/setting unavailable
    have wpctl || return 0
    wpctl settings --save "$AUTOSWITCH_KEY" "$1" >/dev/null 2>&1 || true
}

recent_sco_errors() {
    # count "corrupted SCO" kernel messages in the last N seconds
    journalctl -k --since "${1:-10} seconds ago" 2>/dev/null \
        | grep -ic "corrupted SCO"
}

wait_for() {
    # wait_for <fn> ; returns 0 as soon as fn succeeds, else 1 after WAIT_SECS
    local fn="$1" i=0
    while ((i < WAIT_SECS)); do
        "$fn" && return 0
        sleep 1
        ((i++))
    done
    "$fn"
}

ensure_connected() {
    if is_connected; then return 0; fi
    notify normal "Headset" "Connecting…"
    bluetoothctl connect "$MAC" >/dev/null 2>&1
    wait_for is_connected
}

# --- Commands ---------------------------------------------------------------
cmd_prep() {
    require_tools

    if ! ensure_connected; then
        notify critical "Headset" "Could not connect $MAC. Put the headset on and retry."
        exit 1
    fi
    if ! wait_for card_present; then
        notify critical "Headset" "Connected, but no audio card appeared."
        exit 1
    fi

    # Pin the profile so the switch does NOT happen mid-call.
    set_autoswitch false

    local hfp
    hfp="$(pick_profile 'headset-head-unit-cvsd')"
    [ -n "$hfp" ] || hfp="$(pick_profile 'headset-head-unit')"
    if [ -z "$hfp" ]; then
        notify critical "Headset" "No HFP/headset profile available on the card."
        set_autoswitch true
        exit 1
    fi

    local attempt=0
    while :; do
        set_profile "$hfp"
        sleep 2
        local errs
        errs="$(recent_sco_errors 5)"
        if source_present && ((errs == 0)); then
            notify normal "Headset ready" "HFP active ($hfp), mic live. Autoswitch paused."
            return 0
        fi
        ((attempt++))
        if ((attempt > REPAIR_RETRIES)); then
            notify critical "Headset" "HFP unstable after ${REPAIR_RETRIES} repairs (SCO errors: $errs). Try re-seating the headset."
            return 1
        fi
        notify normal "Headset" "Repairing SCO link (attempt $attempt)…"
        bluetoothctl disconnect "$MAC" >/dev/null 2>&1
        sleep 2
        bluetoothctl connect "$MAC" >/dev/null 2>&1
        wait_for card_present
    done
}

cmd_restore() {
    require_tools
    set_autoswitch true
    if ! card_present; then
        notify normal "Headset" "Not connected — nothing to restore."
        return 0
    fi
    local a2dp
    a2dp="$(pick_profile 'a2dp-sink')"
    if set_profile "$a2dp"; then
        notify normal "Headset" "Back to high-quality output (${a2dp:-a2dp-sink}). Autoswitch on."
    else
        notify critical "Headset" "Could not restore A2DP profile."
    fi
}

cmd_status() {
    local conn prof src errs
    conn=$(is_connected && echo yes || echo no)
    prof=$(card_present && active_profile || echo "-")
    src=$(source_present && echo yes || echo no)
    errs=$(recent_sco_errors 30)
    notify normal "Headset status" \
        "connected=$conn  profile=$prof  mic-source=$src  recent-SCO-errors=$errs"
}

# --- Dispatch ---------------------------------------------------------------
case "${1:-}" in
    prep)    cmd_prep ;;
    restore) cmd_restore ;;
    status)  cmd_status ;;
    *)
        echo "Usage: $0 {prep|restore|status}" >&2
        exit 2
        ;;
esac
