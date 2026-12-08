#!/bin/bash

SAVE_DIR="$HOME/Pictures"
mkdir -p "$SAVE_DIR"

FILE="$SAVE_DIR/screenshot_$(date +%F_%H-%M-%S).png"

# focused monitor screenshot
if [[ "$1" == "-o" ]]; then
  MONITOR=$(swaymsg -t get_outputs | jq -r '.[] | select(.focused==true).rect | "\(.x),\(.y) \(.width)x\(.height)"')
  grim -g "$MONITOR" "$FILE"

# all monitors screenshot
elif [[ "$1" == "-p" ]]; then
  grim "$FILE"

# region selector screenshot
elif [[ "$1" == "-q" ]]; then
  grim -g "$(slurp)" "$FILE"
else
  notify-send "Screenshot Failed" "Invalid flag: $1"
  exit 1
fi

# clipboard
wl-copy <"$FILE"

# notification
notify-send "Screenshot Saved" "$FILE copied to clipboard"
