#!/bin/bash
# Interactive fzf picker to set the default PipeWire/PulseAudio input source.
# Skips monitor sources (loopbacks). Moves all active source outputs to the new source.

declare -A SOURCE_MAP

while IFS= read -r line; do
  if [[ "$line" =~ ^Source\ #([0-9]+) ]]; then
    current_id="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^[[:space:]]*Name:\ (.+) ]]; then
    SOURCE_MAP["$current_id,name"]="${BASH_REMATCH[1]}"
  elif [[ "$line" =~ ^[[:space:]]*Description:\ (.+) ]]; then
    SOURCE_MAP["$current_id,desc"]="${BASH_REMATCH[1]}"
  fi
done < <(pactl list sources)

default_source=$(pactl info | awk '/Default Source:/ {print $3}')

ids=()
for key in "${!SOURCE_MAP[@]}"; do
  [[ "$key" == *",name" ]] && ids+=("${key%,name}")
done

IFS=$'\n' sorted_ids=($(sort -n <<<"${ids[*]}")); unset IFS

menu_items=()
valid_ids=()
for id in "${sorted_ids[@]}"; do
  name="${SOURCE_MAP["$id,name"]}"
  desc="${SOURCE_MAP["$id,desc"]}"
  # Skip monitor sources
  [[ "$name" == *.monitor ]] && continue
  marker=""
  [[ "$name" == "$default_source" ]] && marker=" ✓ (current)"
  menu_items+=("$desc$marker")
  valid_ids+=("$id")
done

if [[ ${#menu_items[@]} -eq 0 ]]; then
  echo "No input sources found."
  sleep 2
  exit 0
fi

selected=$(printf '%s\n' "${menu_items[@]}" | \
  fzf --prompt="Audio Input > " \
      --height=40% \
      --border=rounded \
      --header="Select default audio input (Enter to apply, Esc to cancel)" \
      --color="header:italic:cyan")

[[ -z "$selected" ]] && exit 0

clean="${selected% ✓ (current)}"

for id in "${valid_ids[@]}"; do
  desc="${SOURCE_MAP["$id,desc"]}"
  name="${SOURCE_MAP["$id,name"]}"
  if [[ "$desc" == "$clean" ]]; then
    pactl set-default-source "$name"
    # Move all active source outputs to the new default
    while read -r output_id; do
      pactl move-source-output "$output_id" "$name" 2>/dev/null
    done < <(pactl list short source-outputs | awk '{print $1}')
    echo "Switched input to: $desc"
    sleep 1
    break
  fi
done
