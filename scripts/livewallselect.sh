#!/usr/bin/env bash
set -euo pipefail

LIVE_DIR="$HOME/.config/livewallpaper"
CACHE_DIR="$HOME/.cache/livewall-thumbs"
LAST_WALL="$HOME/.cache/livewall-last.mp4"
ROFI_CONFIG="$HOME/.config/rofi/applets/config-wallpaper.rasi"

[[ -d "$LIVE_DIR" ]] || {
  echo "❌ Not found: $LIVE_DIR"
  exit 1
}
mkdir -p "$CACHE_DIR"

# Build rofi menu
SELECTED_WALL=$(
  while IFS= read -r vid; do
    name="$(basename "$vid")"
    thumb="$CACHE_DIR/${name%.*}.jpg"
    [[ -f "$thumb" ]] || ffmpeg -y -ss 1 -i "$vid" -vframes 1 -vf scale=256:-2 -q:v 5 "$thumb" &>/dev/null
    printf "%s\0icon\x1f%s\n" "$name" "$thumb"
  done < <(find "$LIVE_DIR" -maxdepth 1 -type f \
    \( -iname "*.mp4" -o -iname "*.mkv" -o -iname "*.webm" -o -iname "*.mov" \) \
    -printf "%T@ %p\n" | sort -nr | cut -d' ' -f2-) |
    rofi -dmenu -i -p "🎬 Wallpaper" -show-icons -config "$ROFI_CONFIG"
)

[[ -z "$SELECTED_WALL" ]] && exit 0

SELECTED_PATH="$LIVE_DIR/$SELECTED_WALL"
THUMB_PATH="$CACHE_DIR/${SELECTED_WALL%.*}.jpg"

# Hardlink instead of copy — no disk I/O, instant
ln -f "$SELECTED_PATH" "$LAST_WALL"

pkill -x mpvpaper &>/dev/null || true
mpvpaper -o "\
--loop \
--no-audio \
--hwdec=vaapi \
--hwdec-codecs=all \
--vd-lavc-dr=yes \
--vo=gpu \
--gpu-api=opengl \
--vf=fps=20 \
--scale=bilinear \
--cscale=bilinear \
--video-sync=audio \
--framedrop=vo \
--priority=idle \
--cache=no \
--demuxer-max-bytes=1MiB" \
  ALL "$LAST_WALL" &

[[ -f "$THUMB_PATH" ]] && "$HOME/.local/lib/scripts/matugen.sh" "$THUMB_PATH"
