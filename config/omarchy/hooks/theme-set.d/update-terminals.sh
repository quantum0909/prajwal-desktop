#!/bin/bash

# Theme-set hook: update running terminals with OSC color sequences
colors_toml="$HOME/.local/state/omarchy/current/theme/colors.toml"

if [[ ! -f $colors_toml ]]; then
  exit 0
fi

osc_seq=$(omarchy-theme-osc "$colors_toml" 2>/dev/null)
[[ -n $osc_seq ]] || exit 0

# Broadcast OSC sequences to all active user PTYs
for pts in /dev/pts/[0-9]*; do
  [[ -c "$pts" && -w "$pts" ]] || continue
  # Only write to terminals owned by current user
  if [[ $(stat -c '%u' "$pts" 2>/dev/null) -eq $(id -u) ]]; then
    printf '%b' "$osc_seq" >"$pts" 2>/dev/null || true
  fi
done
