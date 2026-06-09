#!/bin/bash
# Outputs current default audio input source info as Waybar JSON.

default_source=$(pactl info 2>/dev/null | awk '/Default Source:/ {print $3}')
[[ -z "$default_source" ]] && echo '{"text":"","tooltip":"No input"}' && exit 0

description=$(pactl list sources 2>/dev/null | awk -v target="$default_source" '
  /^Source #/ { found=0 }
  /Name:/ { if ($2 == target) found=1 }
  /Description:/ { if (found) { sub(/.*Description: /, ""); print; exit } }
')

lower="${description,,}"
if [[ "$lower" == *monitor* ]]; then
  icon="󰔐"
elif [[ "$lower" == *headphone* || "$lower" == *headset* ]]; then
  icon="󰋎"
elif [[ "$lower" == *bluetooth* || "$lower" == *bt* ]]; then
  icon="󰂰"
elif [[ "$lower" == *usb* ]]; then
  icon="󰒓"
elif [[ "$lower" == *webcam* || "$lower" == *camera* ]]; then
  icon="󰄀"
else
  icon="󰍬"
fi

short=$(echo "$description" | sed \
  -e 's/ Analog Stereo$//' \
  -e 's/ Digital Stereo (HDMI)$/ HDMI/' \
  -e 's/Built-in Audio/Built-in/' \
  -e 's/ High Definition Audio Controller//' \
  -e 's/Monitor of /Mon: /')

printf '{"text":"%s %s","tooltip":"%s"}\n' "$icon" "$short" "$description"
