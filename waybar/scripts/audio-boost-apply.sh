#!/bin/bash
# Apply the saved boost for the current default sink (or 100% if none saved).
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/waybar/audio-boost.conf"

DEFAULT_SINK=$(pactl info 2>/dev/null | awk '/Default Sink:/ {print $3}')
[[ -z "$DEFAULT_SINK" ]] && exit 0

BOOST=100
if [[ -f "$CONF" ]]; then
    SAVED=$(grep "^${DEFAULT_SINK}=" "$CONF" 2>/dev/null | cut -d= -f2 | tail -1)
    [[ -n "$SAVED" ]] && BOOST="$SAVED"
fi

pactl set-sink-volume "$DEFAULT_SINK" "${BOOST}%"
