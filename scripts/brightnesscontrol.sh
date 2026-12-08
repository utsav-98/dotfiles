#!/usr/bin/env bash

scrDir=$(dirname "$(realpath "$0")")
# shellcheck disable=SC1091
source "$scrDir/globalcontrol.sh"

# Check if SwayOSD is installed
use_swayosd=false
isNotify=${BRIGHTNESS_NOTIFY:-true}
if command -v swayosd-client >/dev/null 2>&1 && pgrep -x swayosd-server >/dev/null; then
  use_swayosd=true
fi

# Icons directory
iconsDir="${iconsDir:-$XDG_DATA_HOME/icons}"
icodir="${iconsDir}/Wallbash-Icon/media"

# Default step
step=${BRIGHTNESS_STEPS:-5}

# -------------------------
# Helper functions
# -------------------------

print_usage() {
  cat <<EOF
Usage: $(basename "$0") <action> [step]

Actions:
    i    Increase brightness
    d    Decrease brightness

Optional:
    step  Brightness change step (default: ${step}%)

Examples:
    $(basename "$0") i 10   # Increase brightness by 10%
    $(basename "$0") d      # Decrease brightness by default step
EOF
  exit 1
}

get_brightness() {
  # Get current brightness in percentage
  brightnessctl -m | grep -o '[0-9]\+%' | head -c-2
}

send_notification() {
  local brightness=$1
  local brightinfo=$2

  # Round to nearest 5 for icon
  angle=$((((brightness + 2) / 5) * 5))
  [ "$angle" -gt 100 ] && angle=100

  ico="${icodir}/knob-${angle}.svg"
  bar=$(seq -s "." $((brightness / 10)) | sed 's/[0-9]//g')
  [[ "${isNotify}" == true ]] && notify-send \
    -a "Brightness Control" \
    -r 7 \
    -t 2000 \
    -i "${ico}" \
    "${brightness}${bar}" \
    "${brightinfo:-backlight}"
}

# -------------------------
# Main logic
# -------------------------

# Determine step from argument
action=$1
step="${2:-$step}"

if [[ -z "$action" ]]; then
  print_usage
fi

# Get device info
brightinfo=$(brightnessctl info | awk -F "'" '/Device/ {print $2}')

case $action in
i | -i)
  # Increase brightness
  if [[ $(get_brightness) -lt 10 ]]; then
    step=1
  fi

  if [[ "$use_swayosd" == true ]]; then
    swayosd-client --brightness raise "$step" && exit 0
  fi

  brightnessctl set +"${step}"%
  send_notification "$(get_brightness)" "$brightinfo"
  ;;
d | -d)
  # Decrease brightness
  if [[ $(get_brightness) -le 10 ]]; then
    step=1
  fi

  if [[ $(get_brightness) -le 1 ]]; then
    brightnessctl set "$step"%
    [[ "$use_swayosd" == true ]] && exit 0
  else
    [[ "$use_swayosd" == true ]] && swayosd-client --brightness lower "$step" && exit 0
    brightnessctl set "${step}"%-
  fi

  send_notification "$(get_brightness)" "$brightinfo"
  ;;
*)
  print_usage
  ;;
esac
