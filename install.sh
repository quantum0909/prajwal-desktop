#!/bin/bash
set -euo pipefail

DRY_RUN=0
WITH_PACKAGES=0
SKIP_SKILLS=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --with-packages) WITH_PACKAGES=1 ;;
    --skip-skills) SKIP_SKILLS=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [--dry-run] [--with-packages] [--skip-skills]

Installs Prajwal's full Omarchy + Hyprland desktop environment:
  - Standalone `ydoucare.yt-music` + 3rd-party plugins (via git links)
  - 18 bundled Omarchy plugins (plugins/)
  - Custom ~/.local/bin scripts (launch-antigravity, omarchy-agent, toggles, etc.)
  - Hyprland configs (Ctrl+Shift+Super+A project picker, shared workspaces, rules)
  - Omarchy configs (shell.json, custom menu, branding, hooks, themes)
  - Terminal configs (starship, alacritty, ghostty, kitty, btop) & ~/.bashrc snippet
  - Gemini/Antigravity config (GEMINI.md, primary agent, hooks, mcp_config.json)
  - Upstream skills (skills-specs.tsv + GSD) + standalone skills (skills/)
  - Optional: Arch/AUR packages (--with-packages)
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

run() {
  if (( DRY_RUN )); then
    echo "[dry-run] $*"
  else
    "$@"
  fi
}

backup_if_exists() {
  local target="$1"
  if [[ -e "$target" && ! -L "$target" ]]; then
    run cp -a "$target" "${target}.bak.$(date +%s)"
  fi
  return 0
}

install_templated_file() {
  local src="$1"
  local dst="$2"
  if (( DRY_RUN )); then
    echo "[dry-run] install $src -> $dst (expanding __HOME__=$HOME)"
    return 0
  fi
  mkdir -p "$(dirname "$dst")"
  if grep -Iq . "$src" 2>/dev/null; then
    sed "s|__HOME__|$HOME|g" "$src" > "$dst"
    [[ -x "$src" ]] && chmod +x "$dst" || true
  else
    cp -a "$src" "$dst"
  fi
}

install_templated_tree() {
  local src_dir="$1"
  local dst_dir="$2"
  [[ -d "$src_dir" ]] || return 0
  while IFS= read -r -d '' file; do
    local rel="${file#$src_dir/}"
    install_templated_file "$file" "$dst_dir/$rel"
  done < <(find "$src_dir" -type f -print0)
}

SCRIPT_DIR=""
TMP_CLONE=""
cleanup() {
  if [[ -n "$TMP_CLONE" && -d "$TMP_CLONE" ]]; then
    rm -rf "$TMP_CLONE"
  fi
}
trap cleanup EXIT

if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
else
  TMP_CLONE="$(mktemp -d)"
  echo "==> Cloning prajwal-desktop..."
  git clone -q --depth 1 https://github.com/quantum0909/prajwal-desktop.git "$TMP_CLONE"
  SCRIPT_DIR="$TMP_CLONE"
fi

# 1. Optional packages
if (( WITH_PACKAGES )); then
  echo "==> Installing Arch packages from packages-pacman.txt..."
  if [[ -f "$SCRIPT_DIR/packages-pacman.txt" ]]; then
    run sudo pacman -S --needed --noconfirm - < "$SCRIPT_DIR/packages-pacman.txt"
  fi
  if [[ -f "$SCRIPT_DIR/packages-aur.txt" ]] && [[ -s "$SCRIPT_DIR/packages-aur.txt" ]]; then
    AUR_HELPER=""
    for h in yay paru; do
      command -v "$h" >/dev/null 2>&1 && { AUR_HELPER="$h"; break; }
    done
    if [[ -n "$AUR_HELPER" ]]; then
      echo "==> Installing AUR packages via $AUR_HELPER..."
      run "$AUR_HELPER" -S --needed --noconfirm - < "$SCRIPT_DIR/packages-aur.txt"
    else
      echo "   Warning: no AUR helper (yay/paru) found; skipping packages-aur.txt"
    fi
  fi
fi

# 2. Omarchy plugins
PLUGINS_DIR="$HOME/.config/omarchy/plugins"
run mkdir -p "$PLUGINS_DIR"

BIG_CUSTOM_REPOS=(
  "ydoucare.yt-music|https://github.com/quantum0909/omarchy-plugin-yt-music.git"
)

THIRD_PARTY_REPOS=(
  "asdfsnlr.omantigravity|https://github.com/asdfsnlr/omantigravity.git"
  "io.github.gokivego.antigravity-usage|https://github.com/gokivego/omarchy-antigravity-usage.git"
)

install_plugin_repo() {
  local id="$1"
  local url="$2"
  if [[ -d "$PLUGINS_DIR/$id/.git" ]]; then
    echo "-> Updating $id"
    run git -C "$PLUGINS_DIR/$id" pull --ff-only -q || true
  elif [[ -d "$PLUGINS_DIR/$id" ]]; then
    echo "-> $id exists (non-git), skipping"
  else
    echo "-> Installing $id from $url"
    if command -v omarchy >/dev/null 2>&1; then
      run omarchy plugin add "$url" --yes
    else
      run git clone -q "$url" "$PLUGINS_DIR/$id"
    fi
  fi
}

echo "==> Installing standalone custom plugins..."
for entry in "${BIG_CUSTOM_REPOS[@]}"; do
  IFS='|' read -r id url <<<"$entry"
  install_plugin_repo "$id" "$url"
done

echo "==> Installing third-party plugins..."
for entry in "${THIRD_PARTY_REPOS[@]}"; do
  IFS='|' read -r id url <<<"$entry"
  install_plugin_repo "$id" "$url"
done

echo "==> Installing bundled small plugins..."
if [[ -d "$SCRIPT_DIR/plugins" ]]; then
  for p in "$SCRIPT_DIR/plugins"/*; do
    [[ -d "$p" ]] || continue
    pid="$(basename "$p")"
    install_templated_tree "$p" "$PLUGINS_DIR/$pid"
  done
fi

# 3. Custom ~/.local/bin scripts
BIN_DIR="$HOME/.local/bin"
run mkdir -p "$BIN_DIR"
echo "==> Installing custom scripts to $BIN_DIR..."
install_templated_tree "$SCRIPT_DIR/bin" "$BIN_DIR"

if [[ -f "$PLUGINS_DIR/ydoucare.yt-music/bin/omarchy-yt-music" ]]; then
  run ln -sf "$PLUGINS_DIR/ydoucare.yt-music/bin/omarchy-yt-music" "$BIN_DIR/omarchy-yt-music"
  run ln -sf "$BIN_DIR/omarchy-yt-music" "$BIN_DIR/omarchy-yandex-music"
fi

# 4. Hyprland configs
HYPR_DIR="$HOME/.config/hypr"
run mkdir -p "$HYPR_DIR"
echo "==> Installing Hyprland configs to $HYPR_DIR..."
for f in "$SCRIPT_DIR/config/hypr"/*; do
  [[ -f "$f" ]] || continue
  base="$(basename "$f")"
  if [[ "$base" == "monitors.lua.example" ]]; then
    [[ -e "$HYPR_DIR/monitors.lua" ]] || install_templated_file "$f" "$HYPR_DIR/monitors.lua"
    continue
  fi
  backup_if_exists "$HYPR_DIR/$base"
  install_templated_file "$f" "$HYPR_DIR/$base"
done

# 5. Omarchy configs (shell, menu, defaults, hooks, branding, themes)
OMARCHY_CFG="$HOME/.config/omarchy"
run mkdir -p "$OMARCHY_CFG"
echo "==> Installing Omarchy configs to $OMARCHY_CFG..."
backup_if_exists "$OMARCHY_CFG/shell.json"
backup_if_exists "$OMARCHY_CFG/extensions/omarchy-menu.jsonc"
install_templated_tree "$SCRIPT_DIR/config/omarchy" "$OMARCHY_CFG"

# 6. Terminal & CLI configs
echo "==> Installing terminal & CLI configs..."
install_templated_tree "$SCRIPT_DIR/config/terminals" "$HOME/.config"

# 7. Gemini / Antigravity config
GEMINI_CFG="$HOME/.gemini/config"
run mkdir -p "$GEMINI_CFG"
echo "==> Installing Gemini/Antigravity config to $GEMINI_CFG..."
backup_if_exists "$GEMINI_CFG/GEMINI.md"
backup_if_exists "$GEMINI_CFG/mcp_config.json"
install_templated_tree "$SCRIPT_DIR/config/gemini" "$GEMINI_CFG"
if (( ! DRY_RUN )); then
  ln -sf "$GEMINI_CFG/agents" "$HOME/.gemini/agents"
fi

# 8. ~/.bashrc additions (idempotent)
if [[ -f "$SCRIPT_DIR/config/bashrc.append" ]] && [[ -f "$HOME/.bashrc" ]]; then
  if ! grep -q "# >>> prajwal-desktop >>>" "$HOME/.bashrc"; then
    echo "==> Appending environment & agy wrapper to ~/.bashrc..."
    if (( DRY_RUN )); then
      echo "[dry-run] append config/bashrc.append to ~/.bashrc"
    else
      printf '\n' >> "$HOME/.bashrc"
      cat "$SCRIPT_DIR/config/bashrc.append" >> "$HOME/.bashrc"
    fi
  fi
fi

# 9. Skills
if (( ! SKIP_SKILLS )); then
  GEMINI_SKILLS="$HOME/.gemini/skills"
  AGENTS_SKILLS="$HOME/.agents/skills"
  run mkdir -p "$GEMINI_SKILLS" "$AGENTS_SKILLS" "$GEMINI_CFG/skills"

  echo "==> Installing upstream skill packs from links..."
  if [[ -f "$SCRIPT_DIR/skills-specs.tsv" ]]; then
    if (( DRY_RUN )); then
      echo "[dry-run] fetch skill packs listed in skills-specs.tsv"
    else
      SKILLS_TMP="$(mktemp -d)"
      while IFS='|' read -r repo_url sub_glob target_name || [[ -n "$repo_url" ]]; do
        [[ -z "$repo_url" || "$repo_url" == \#* ]] && continue
        rname="$(basename "$repo_url" .git)"
        echo "-> Fetching $rname ($sub_glob)"
        if git clone -q --depth 1 "$repo_url" "$SKILLS_TMP/$rname" 2>/dev/null; then
          # Expand glob inside repo root safely
          while IFS= read -r src_path; do
            [[ -f "$src_path/SKILL.md" ]] || continue
            sname="$target_name"
            [[ "$sname" == "auto" ]] && sname="$(basename "$src_path")"
            rm -rf "$GEMINI_SKILLS/$sname"
            mkdir -p "$GEMINI_SKILLS/$sname"
            tar -C "$src_path" --exclude='.git' --exclude='target' --exclude='node_modules' --exclude='__pycache__' -cf - . | tar -C "$GEMINI_SKILLS/$sname" -xf -
          done < <(compgen -G "$SKILLS_TMP/$rname/$sub_glob" || true)
        else
          echo "   Warning: failed to clone $repo_url"
        fi
      done < "$SCRIPT_DIR/skills-specs.tsv"
      rm -rf "$SKILLS_TMP"
    fi
  fi

  if command -v npx >/dev/null 2>&1; then
    echo "==> Installing GSD skills via get-shit-done-cc..."
    run npx -y get-shit-done-cc --gemini --global || true
    run npx -y get-shit-done-cc --antigravity --global || true
  else
    echo "   Warning: npx not found; skipping get-shit-done-cc (install nodejs/npm to auto-install gsd-* skills)"
  fi

  echo "==> Installing standalone local skills..."
  if [[ -d "$SCRIPT_DIR/skills" ]]; then
    if (( DRY_RUN )); then
      echo "[dry-run] copy standalone skills from skills/ to $GEMINI_SKILLS"
    else
      cp -a "$SCRIPT_DIR/skills/." "$GEMINI_SKILLS/"
    fi
  fi

  if (( ! DRY_RUN )); then
    [[ -e "$GEMINI_SKILLS/reverse-engineer-anything" && ! -e "$GEMINI_SKILLS/rea" ]] && \
      ln -sf "$GEMINI_SKILLS/reverse-engineer-anything" "$GEMINI_SKILLS/rea"
    for s in "$GEMINI_SKILLS"/*; do
      [[ -d "$s" ]] || continue
      name="$(basename "$s")"
      [[ -e "$AGENTS_SKILLS/$name" ]] || ln -sf "$s" "$AGENTS_SKILLS/$name"
      [[ -e "$GEMINI_CFG/skills/$name" ]] || ln -sf "$s" "$GEMINI_CFG/skills/$name"
    done
  fi
fi

# 10. Apply theme & reload services
if [[ -f "$SCRIPT_DIR/config/omarchy/current-theme.txt" ]] && command -v omarchy >/dev/null 2>&1; then
  THEME_NAME="$(cat "$SCRIPT_DIR/config/omarchy/current-theme.txt")"
  if [[ -n "$THEME_NAME" && -d "$OMARCHY_CFG/themes/$THEME_NAME" ]]; then
    echo "==> Applying theme: $THEME_NAME"
    run omarchy theme set "$THEME_NAME" || true
  fi
fi

echo "==> Reloading Hyprland & Omarchy shell..."
command -v hyprctl >/dev/null 2>&1 && run hyprctl reload || true
command -v omarchy >/dev/null 2>&1 && run omarchy restart shell || true

echo "Done! Prajwal's desktop environment is ready."
