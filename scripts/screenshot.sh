#!/usr/bin/env bash

# وابسته‌ها: grim, slurp, wl-clipboard, swappy (یا satty), tesseract (اختیاری), imagemagick (اختیاری)

USAGE() {
  cat <<EOF
Usage: $(basename "$0") [option]

Options:
  p     Full screen
  s     Select area
  sf    Select area (frozen)
  m     Focused monitor
  sc    OCR (select area, frozen)
EOF
}

# temp file
temp_screenshot=$(mktemp -t screenshot_XXXXXX.png)

# save location
XDG_PICTURES_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}"
save_dir="${2:-$XDG_PICTURES_DIR/Screenshots}"
save_file=$(date +'%y%m%d_%Hh%Mm%Ss_screenshot.png')

mkdir -p "$save_dir"

# annotation tool
annotation_tool="swappy"
command -v swappy >/dev/null || annotation_tool="satty"

# notify helper
notify() {
  notify-send "Screenshot" "$1"
}

take_screenshot() {
  case "$1" in
  screen)
    grim "$temp_screenshot"
    ;;
  area)
    grim -g "$(slurp)" "$temp_screenshot"
    ;;
  frozen)
    grim -g "$(slurp)" "$temp_screenshot"
    ;;
  output)
    grim -o "$(hyprctl monitors -j | jq -r '.[] | select(.focused==true).name')" "$temp_screenshot"
    ;;
  esac

  if [ ! -f "$temp_screenshot" ]; then
    notify "Failed to take screenshot"
    exit 1
  fi

  # annotate + save
  if command -v "$annotation_tool" >/dev/null; then
    if [ "$annotation_tool" = "swappy" ]; then
      swappy -f "$temp_screenshot" -o "$save_dir/$save_file"
    else
      satty -f "$temp_screenshot" -o "$save_dir/$save_file" --copy-command wl-copy
    fi
  else
    cp "$temp_screenshot" "$save_dir/$save_file"
  fi

  notify "Saved: $save_dir/$save_file"
  rm -f "$temp_screenshot"
}

ocr_screenshot() {
  grim -g "$(slurp)" "$temp_screenshot" || {
    notify "Screenshot failed"
    exit 1
  }

  # optional preprocessing
  if command -v magick >/dev/null; then
    magick "$temp_screenshot" \
      -colorspace gray \
      -contrast-stretch 0 \
      -level 15%,85% \
      -resize 400% \
      -sharpen 0x1 \
      "$temp_screenshot"
  fi

  if ! command -v tesseract >/dev/null; then
    notify "Tesseract not installed"
    exit 1
  fi

  text=$(tesseract "$temp_screenshot" stdout 2>/dev/null)
  echo -n "$text" | wl-copy

  notify "OCR copied to clipboard"
  rm -f "$temp_screenshot"
}

case "$1" in
p)
  take_screenshot "screen"
  ;;
s)
  take_screenshot "area"
  ;;
sf)
  take_screenshot "frozen"
  ;;
m)
  take_screenshot "output"
  ;;
sc)
  ocr_screenshot
  ;;
*)
  USAGE
  ;;
esac
