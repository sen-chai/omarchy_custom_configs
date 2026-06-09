#!/bin/bash
# fzf TUI to set audio boost for the current default sink.
# Saves per-device config and applies immediately.
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/waybar/audio-boost.conf"
touch "$CONF"

DEFAULT_SINK=$(pactl info 2>/dev/null | awk '/Default Sink:/ {print $3}')
if [[ -z "$DEFAULT_SINK" ]]; then
    echo "No audio output active." && sleep 2 && exit 1
fi

DESCRIPTION=$(pactl list sinks 2>/dev/null | awk -v target="$DEFAULT_SINK" '
  /^Sink #/ { found=0 }
  /Name:/ { if ($2 == target) found=1 }
  /Description:/ { if (found) { sub(/.*Description: /, ""); print; exit } }
')

CURRENT=100
SAVED=$(grep "^${DEFAULT_SINK}=" "$CONF" 2>/dev/null | cut -d= -f2 | tail -1)
[[ -n "$SAVED" ]] && CURRENT="$SAVED"

PRESETS=(100 110 120 130 140 150 160 175 200)
menu_items=()
for p in "${PRESETS[@]}"; do
    if [[ "$p" == "$CURRENT" ]]; then
        menu_items+=("${p}% ✓ (current)")
    else
        menu_items+=("${p}%")
    fi
done
menu_items+=("Custom...")

selected=$(printf '%s\n' "${menu_items[@]}" | \
    fzf --prompt="Boost > " \
        --height=60% \
        --border=rounded \
        --header="Audio Boost — $DESCRIPTION    [current: ${CURRENT}%]" \
        --color="header:italic:cyan" \
        --no-sort)

[[ -z "$selected" ]] && exit 0

if [[ "$selected" == "Custom..." ]]; then
    echo -n "Enter boost % (100–300): "
    read -r custom
    [[ ! "$custom" =~ ^[0-9]+$ ]] && echo "Invalid — must be a number." && sleep 1 && exit 1
    boost="$custom"
else
    boost="${selected/% ✓ (current)/}"
    boost="${boost//%/}"
    boost="${boost// /}"
fi

# Save to config — update if exists, append if new
if grep -q "^${DEFAULT_SINK}=" "$CONF" 2>/dev/null; then
    sed -i "s|^${DEFAULT_SINK}=.*|${DEFAULT_SINK}=${boost}|" "$CONF"
else
    echo "${DEFAULT_SINK}=${boost}" >> "$CONF"
fi

pactl set-sink-volume "$DEFAULT_SINK" "${boost}%"

# Refresh Waybar audio-boost module immediately
pkill -RTMIN+11 waybar 2>/dev/null

echo "✓ Boost set to ${boost}% for $DESCRIPTION"
sleep 1
