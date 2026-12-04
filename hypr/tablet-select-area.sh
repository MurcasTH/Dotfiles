#!/usr/bin/env bash
set -euo pipefail

# Prevent multiple simultaneous selectors.
exec 9>"${XDG_RUNTIME_DIR:?}/wacom-region-selector.lock"
flock -n 9 || exit 0

# Escape leaves both the saved region and current mapping unchanged.
if ! selection=$(slurp -a 8:5 -f '%x %y %w %h' </dev/null); then
  exit 0
fi

read -r x y width height <<<"$selection"

[[ $x =~ ^-?[0-9]+$ && $y =~ ^-?[0-9]+$ ]] || exit 1
[[ $width =~ ^[0-9]+$ && $height =~ ^[0-9]+$ ]] || exit 1
((width > 0 && height > 0)) || exit 1

hyprctl eval "wacomSetRegion($x, $y, $width, $height)"
