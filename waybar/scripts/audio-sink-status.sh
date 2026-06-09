#!/bin/bash
# Outputs current default audio sink info as Waybar JSON.

default_sink=$(pactl info 2>/dev/null | awk '/Default Sink:/ {print $3}')
[[ -z "$default_sink" ]] && echo '{"text":"","tooltip":"No audio"}' && exit 0

description=$(pactl list sinks 2>/dev/null | awk -v target="$default_sink" '
  /^Sink #/ { found=0 }
  /Name:/ { if ($2 == target) found=1 }
  /Description:/ { if (found) { sub(/.*Description: /, ""); print; exit } }
')

# Pick icon based on sink description keywords
lower="${description,,}"
if [[ "$lower" == *headphone* || "$lower" == *headset* ]]; then
  icon=""
elif [[ "$lower" == *hdmi* || "$lower" == *displayport* || "$lower" == *dp* ]]; then
  icon="󰡀"
elif [[ "$lower" == *bluetooth* || "$lower" == *bt* ]]; then
  icon="󰂰"
elif [[ "$lower" == *usb* ]]; then
  icon="󰒓"
else
  icon="󰕾"
fi

# Shorten description for display
short=$(echo "$description" | sed \
  -e 's/ Analog Stereo$//' \
  -e 's/ Digital Stereo (HDMI)$/ HDMI/' \
  -e 's/ Digital Stereo (DisplayPort)$/ DP/' \
  -e 's/Built-in Audio/Built-in/' \
  -e 's/ High Definition Audio Controller//')

printf '{"text":"%s %s","tooltip":"%s"}\n' "$icon" "$short" "$description"
