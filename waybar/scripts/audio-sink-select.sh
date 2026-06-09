#!/bin/bash
# Interactive fzf picker to set the default PipeWire/PulseAudio output sink.
# Moves all active streams to the newly selected sink.

declare -A SINK_MAP

while IFS= read -r line; do
  if [[ "$line" =~ ^Sink\ #([0-9]+) ]]; then
    current_id="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^[[:space:]]*Name:\ (.+) ]]; then
    SINK_MAP["$current_id,name"]="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^[[:space:]]*Description:\ (.+) ]]; then
    SINK_MAP["$current_id,desc"]="${BASH_REMATCH[1]}"
  fi
done < <(pactl list sinks)

default_sink=$(pactl info | awk '/Default Sink:/ {print $3}')

labels=()
ids=()
for key in "${!SINK_MAP[@]}"; do
  [[ "$key" == *",name" ]] && ids+=("${key%,name}")
done

IFS=$'\n' sorted_ids=($(sort -n <<<"${ids[*]}")); unset IFS

menu_items=()
for id in "${sorted_ids[@]}"; do
  name="${SINK_MAP["$id,name"]}"
  desc="${SINK_MAP["$id,desc"]}"
  marker=""
  [[ "$name" == "$default_sink" ]] && marker=" ✓ (current)"
  menu_items+=("$desc$marker")
done

selected=$(printf '%s\n' "${menu_items[@]}" | \
  fzf --prompt="Audio Output > " \
      --height=40% \
      --border=rounded \
      --header="Select default audio output (Enter to apply, Esc to cancel)" \
      --color="header:italic:cyan")

[[ -z "$selected" ]] && exit 0

# Strip the marker suffix to get the clean description
clean="${selected% ✓ (current)}"

for id in "${sorted_ids[@]}"; do
  desc="${SINK_MAP["$id,desc"]}"
  name="${SINK_MAP["$id,name"]}"
  if [[ "$desc" == "$clean" ]]; then
    pactl set-default-sink "$name"
    # Move all active sink inputs to the new default
    while read -r input_id; do
      pactl move-sink-input "$input_id" "$name" 2>/dev/null
    done < <(pactl list short sink-inputs | awk '{print $1}')
    echo "Switched to: $desc"
    sleep 1
    break
  fi
done
