#!/bin/bash
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/quantum0909/prajwal-desktop/main"
PLUGINS_DIR="$HOME/.config/omarchy/plugins"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="$HOME/.config/omarchy"

mkdir -p "$PLUGINS_DIR" "$BIN_DIR" "$CONFIG_DIR"

CUSTOM_REPOS=(
  "ydoucare.apps-refresh|https://github.com/quantum0909/omarchy-plugin-apps-refresh.git"
  "ydoucare.audio|https://github.com/quantum0909/omarchy-plugin-audio.git"
  "ydoucare.audio-switch|https://github.com/quantum0909/omarchy-plugin-audio-switch.git"
  "ydoucare.bar|https://github.com/quantum0909/omarchy-plugin-bar.git"
  "ydoucare.bg-reaper|https://github.com/quantum0909/omarchy-plugin-bg-reaper.git"
  "ydoucare.docker-toggle|https://github.com/quantum0909/omarchy-plugin-docker-toggle.git"
  "ydoucare.figma-fonthelper|https://github.com/quantum0909/omarchy-plugin-figma-fonthelper.git"
  "ydoucare.mathfix|https://github.com/quantum0909/omarchy-plugin-mathfix.git"
  "ydoucare.net-speed|https://github.com/quantum0909/omarchy-plugin-net-speed.git"
  "ydoucare.orca-chat|https://github.com/quantum0909/omarchy-plugin-orca-chat.git"
  "ydoucare.screen-off|https://github.com/quantum0909/omarchy-plugin-screen-off.git"
  "ydoucare.sys-usage|https://github.com/quantum0909/omarchy-plugin-sys-usage.git"
  "ydoucare.vtu-sync|https://github.com/quantum0909/omarchy-plugin-vtu-sync.git"
  "ydoucare.wallpaper-control|https://github.com/quantum0909/omarchy-plugin-wallpaper-control.git"
  "ydoucare.youtube-toggle|https://github.com/quantum0909/omarchy-plugin-youtube-toggle.git"
  "ydoucare.yt-music|https://github.com/quantum0909/omarchy-plugin-yt-music.git"
  "ydoucare.ytmusic-toggle|https://github.com/quantum0909/omarchy-plugin-ytmusic-toggle.git"
)

THIRD_PARTY_REPOS=(
  "asdfsnlr.omantigravity|https://github.com/asdfsnlr/omantigravity.git"
  "davedes.omcontrol|https://github.com/Davedes83/OmaControl.git"
  "io.github.gokivego.antigravity-usage|https://github.com/gokivego/omarchy-antigravity-usage.git"
)

install_plugin() {
  local id="$1"
  local url="$2"
  if [[ -d "$PLUGINS_DIR/$id" ]]; then
    echo "-> $id already exists, skipping"
  else
    echo "-> Installing $id from $url"
    omarchy plugin add "$url" --yes
  fi
}

echo "==> Installing custom plugins..."
for entry in "${CUSTOM_REPOS[@]}"; do
  IFS='|' read -r id url <<<"$entry"
  install_plugin "$id" "$url"
done

echo "==> Installing third-party plugins..."
for entry in "${THIRD_PARTY_REPOS[@]}"; do
  IFS='|' read -r id url <<<"$entry"
  install_plugin "$id" "$url"
done

echo "==> Installing omarchy.background override..."
if [[ ! -d "$PLUGINS_DIR/omarchy.background" ]]; then
  git clone -q https://github.com/quantum0909/omarchy-background-override.git "$PLUGINS_DIR/omarchy.background"
else
  echo "-> omarchy.background already exists, skipping"
fi

echo "==> Installing helper scripts to $BIN_DIR..."
SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
SCRIPTS=(
  omarchy-sync-appimages
  omarchy-audio-switch
  bg-reaper
  docker-toggle
  figma-fonthelper
  obsidian-mathfix
  sys-stat
  orca-chat-toggle
  screen-off
  btop-toggle
  wallpaper-cycler
  ytm-toggle
  ytm-close
  yt-toggle
)

for s in "${SCRIPTS[@]}"; do
  if [[ -f "$SCRIPT_DIR/bin/$s" ]]; then
    cp "$SCRIPT_DIR/bin/$s" "$BIN_DIR/$s"
  else
    curl -fsSL "$REPO_RAW/bin/$s" -o "$BIN_DIR/$s"
  fi
  chmod +x "$BIN_DIR/$s"
done

if [[ -f "$PLUGINS_DIR/ydoucare.yt-music/bin/omarchy-yt-music" ]]; then
  ln -sf "$PLUGINS_DIR/ydoucare.yt-music/bin/omarchy-yt-music" "$BIN_DIR/omarchy-yt-music"
fi

echo "==> Applying shell.json layout..."
if [[ -f "$CONFIG_DIR/shell.json" ]]; then
  cp "$CONFIG_DIR/shell.json" "$CONFIG_DIR/shell.json.bak.$(date +%s)"
fi

if [[ -f "$SCRIPT_DIR/shell.json" ]]; then
  sed "s|__HOME__|$HOME|g" "$SCRIPT_DIR/shell.json" > "$CONFIG_DIR/shell.json"
else
  curl -fsSL "$REPO_RAW/shell.json" | sed "s|__HOME__|$HOME|g" > "$CONFIG_DIR/shell.json"
fi

echo "==> Restarting Omarchy shell..."
omarchy restart shell || true

echo "Done! Prajwal's desktop plugins and bar layout are installed."
