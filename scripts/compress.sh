#!/usr/bin/env bash
set -euo pipefail

DIR="$HOME/.config/livewallpaper"

cd "$DIR"

for f in *.mp4; do
  [[ -f "$f" ]] || continue

  base="${f%.mp4}"
  out="${base}-compressed.mp4"

  # skip if already compressed exists
  if [[ -f "$out" ]]; then
    echo "⏭️ Skipping (already exists): $out"
    continue
  fi

  echo "🔧 Compressing: $f -> $out"

  ffmpeg -i "$f" \
    -vf "scale=1280:-2" \
    -c:v libx264 \
    -preset veryfast \
    -crf 28 \
    -an \
    "$out"
done

echo "✅ Compression done"
