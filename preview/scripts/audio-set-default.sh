#!/bin/bash
# audio-set-default.sh — setzt den Default-Sink explizit und zieht Streams um,
# damit Waybar (pulseaudio-Modul folgt immer dem Default-Sink) das tatsächlich
# hörbare Gerät spiegelt und Mausrad/Mute es steuern.
#
# Aufruf:
#   audio-set-default.sh <pattern> [unmute]   -> Default = erster Sink, dessen
#                                                Name <pattern> enthält; mit
#                                                "unmute" wird er entmutet.
#   audio-set-default.sh fallback             -> Default = erster Nicht-Bluetooth-
#                                                Sink (Mute-Status bleibt unberührt).

PATTERN="$1"
DO_UNMUTE="$2"
[ -z "$PATTERN" ] && exit 1

find_sink() {
    if [ "$PATTERN" = "fallback" ]; then
        pactl list short sinks | awk '{print $2}' | grep -v '^bluez_output' | head -n1
    else
        pactl list short sinks | awk '{print $2}' | grep -m1 -F "$PATTERN"
    fi
}

# Bei Bluetooth-Connect kann der Sink ein paar Sekunden brauchen, bis er auftaucht.
SINK=""
for _ in $(seq 1 25); do
    SINK="$(find_sink)"
    [ -n "$SINK" ] && break
    sleep 0.2
done

if [ -z "$SINK" ]; then
    notify-send "Audio" "Kein Sink für '$PATTERN' gefunden"
    exit 1
fi

pactl set-default-sink "$SINK"
[ "$DO_UNMUTE" = "unmute" ] && pactl set-sink-mute "$SINK" 0

# laufende Streams auf den neuen Default-Sink umziehen
for id in $(pactl list short sink-inputs | awk '{print $1}'); do
    pactl move-sink-input "$id" "$SINK" 2>/dev/null
done
