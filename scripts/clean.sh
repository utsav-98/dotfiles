#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/.config/livewallpaper"

cd "$DIR"

for f in *.mp4; do
  [[ -f "$f" ]] || continue

  # skip already compressed files
  if [[ "$f" == *"-compressed.mp4" ]]; then
    continue
  fi

  base="${f%.mp4}"
  compressed="${base}-compressed.mp4"

  if [[ -f "$compressed" ]]; then
    echo "🗑️ Removing original: $f (compressed exists)"
    rm "$f"
  else
    echo "⚠️ No compressed version found for: $f (keeping)"
  fi
done

echo "✅ Cleanup done"
