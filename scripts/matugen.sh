#!/usr/bin/env bash
set -euo pipefail

# If argument is passed → use it (for live wallpapers)
# Else fallback to symlink (for static wallpapers)
if [[ -n "${1:-}" ]]; then
  WALL="$1"
else
  WALL="$(readlink -f "$HOME/.local/share/bg")"
fi

# --- Validate ---
if [[ ! -f "$WALL" ]]; then
  echo "❌ Wallpaper not found: $WALL"
  exit 1
fi

echo "🎨 Generating colors from: $WALL"

# --- Run matugen ---
matugen image "$WALL" --source-color-index 0

echo "🎨 Theme generated"

# --- Notification (non-blocking) ---
notify-send "Theme Updated" "Matugen applied new colors" >/dev/null 2>&1 &
