#!/bin/bash
# Waybar JSON status for current sink's audio boost level.
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/waybar/audio-boost.conf"

DEFAULT_SINK=$(pactl info 2>/dev/null | awk '/Default Sink:/ {print $3}')
if [[ -z "$DEFAULT_SINK" ]]; then
    echo '{"text":"","tooltip":"No audio output"}'
    exit 0
fi

BOOST=100
if [[ -f "$CONF" ]]; then
    SAVED=$(grep "^${DEFAULT_SINK}=" "$CONF" 2>/dev/null | cut -d= -f2 | tail -1)
    [[ -n "$SAVED" ]] && BOOST="$SAVED"
fi

DESCRIPTION=$(pactl list sinks 2>/dev/null | awk -v target="$DEFAULT_SINK" '
  /^Sink #/ { found=0 }
  /Name:/ { if ($2 == target) found=1 }
  /Description:/ { if (found) { sub(/.*Description: /, ""); print; exit } }
')

if (( BOOST > 100 )); then
    icon="󰝝"
    css_class="boosted"
else
    icon="󰝞"
    css_class=""
fi

printf '{"text":"%s %s%%","tooltip":"%s: %s%%","class":"%s"}\n' \
    "$icon" "$BOOST" "$DESCRIPTION" "$BOOST" "$css_class"
