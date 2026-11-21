#!/bin/bash
CONFIG_DIR="${CONFIG_DIR:-$HOME/.config/sketchybar}"
source "$CONFIG_DIR/colors.sh"

focused="$(aerospace list-workspaces --focused 2>/dev/null)" || exit 0
occupied="$(aerospace list-workspaces --monitor all --empty no 2>/dev/null)" || exit 0
workspaces="$(printf '%s\n%s\n' "$occupied" "$focused" | sed '/^$/d' | LC_ALL=C sort -uV)"

cache="$HOME/.cache/sketchybar/aerospace-spaces.count"
previous=0
if [[ -f "$cache" ]]; then
  read -r previous < "$cache"
fi

args=()
count=0
while IFS= read -r workspace; do
  [[ -n "$workspace" ]] || continue
  count=$((count + 1))
  name="space.aerospace.$count"
  if ((count > previous)); then
    args+=(--add item "$name" left --move "$name" before space.padr)
  fi
  if [[ "$workspace" == "$focused" ]]; then
    fill="$ACCENT"
    width=20
  else
    fill="$TEXT3"
    width=5
  fi
  printf -v click 'aerospace workspace -- %q' "$workspace"
  args+=(--set "$name" drawing=on icon.drawing=off label="" label.width="$width"
         label.padding_left=0 label.padding_right=0 padding_right=5
         background.drawing=on background.color="$fill" background.height=10
         background.corner_radius=2 click_script="$click")
done <<< "$workspaces"

for ((i = count + 1; i <= previous; i++)); do
  args+=(--set "space.aerospace.$i" drawing=off)
done
if ((count > previous)); then
  args+=(--remove spaces.seg
         --add bracket spaces.seg '/space\..*/'
         --set spaces.seg background.color="$LINE" background.height="$((NOTCH_H - 2))" background.drawing=on)
fi
if ((${#args[@]})) && sketchybar "${args[@]}" && ((count > previous)); then
  printf '%s\n' "$count" > "$cache"
fi
