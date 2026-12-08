#!/bin/bash
OUT=/tmp/i3_memory.txt
while true; do
  free -h | awk '/Mem:/ {print $3 "/" $2}' >"$OUT"
  sleep 5
done
