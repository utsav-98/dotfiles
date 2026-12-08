#!/usr/bin/env bash

set -e

killall -e xdg-desktop-portal-hyprland 2>/dev/null || true
killall -e xdg-desktop-portal 2>/dev/null || true

sleep 1

if [ -d /run/current-system/sw/libexec ]; then
  libDir="/run/current-system/sw/libexec"
else
  libDir="/usr/lib"
fi

"$libDir/xdg-desktop-portal-hyprland" &
sleep 1
"$libDir/xdg-desktop-portal" &

disown

exit 0
