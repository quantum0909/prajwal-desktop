# PRD — `prajwal-desktop`

## Problem
Migrating a customized Omarchy + Hyprland Linux desktop to a new PC requires restoring bar plugins, custom scripts, Hyprland keybindings/rules, themes, terminal configs, Gemini CLI setup, agent skills, and Arch packages without manual setup or broken hardcoded paths.

## Core Features
1. **One-command installer (`install.sh`):** Supports `--dry-run`, `--with-packages`, `--skip-skills`, and `curl | bash` execution.
2. **Portable configs (`__HOME__` templating):** Substitutes `$HOME` across Hyprland Lua, Omarchy `shell.json`/menus/hooks, QML plugins, `~/.local/bin/` scripts, and Gemini `mcp_config.json`.
3. **Consolidated plugins:** 18 custom/cloned plugins bundled in `plugins/`, `ydoucare.yt-music` via standalone repo, and 3rd-party plugins (`omantigravity`, `antigravity-usage`) via upstream links.
4. **Linked + standalone skills:** 13 upstream skill packs via `skills-specs.tsv` + GSD via `npx get-shit-done-cc` + 33 standalone skills in `skills/`.
5. **Package snapshots:** `packages-pacman.txt` (210 official) and `packages-aur.txt` (3 AUR).

## Acceptance Criteria
- `bash -n install.sh` passes.
- `./install.sh --dry-run` exits `0`.
- Zero hardcoded `/home/ydoucare` paths in `config/`, `bin/`, `plugins/`.
- `prajwal-desktop` + `omarchy-plugin-yt-music` pushed cleanly to `quantum0909`.
