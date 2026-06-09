#!/bin/bash
# Watches for sink changes and applies saved boost automatically.
# Runs as a systemd user service.
APPLY="${XDG_CONFIG_HOME:-$HOME/.config}/waybar/scripts/audio-boost-apply.sh"

apply_and_notify() {
    sleep 0.5  # brief wait for sink to be fully ready
    "$APPLY"
    pkill -RTMIN+11 waybar 2>/dev/null
}

pactl subscribe 2>/dev/null \
    | grep --line-buffered -E "Event 'new' on sink|Event 'change' on server" \
    | while read -r _; do
        apply_and_notify
    done
