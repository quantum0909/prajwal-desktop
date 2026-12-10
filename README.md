# Prajwal's Desktop (`prajwal-desktop`)

Complete, portable backup & one-command installer for migrating my Omarchy + Hyprland desktop environment to a new PC.

## One-Line Install (New PC)

```bash
curl -fsSL https://raw.githubusercontent.com/quantum0909/prajwal-desktop/main/install.sh | bash
```

With full Arch/AUR package installation:

```bash
git clone https://github.com/quantum0909/prajwal-desktop.git
cd prajwal-desktop
./install.sh --with-packages
```

Dry run (preview without modifying anything):

```bash
./install.sh --dry-run
```

## What's Included

1. **Hyprland (`config/hypr/`):**
   - `bindings.lua`: `Super+Shift+Ctrl+A` Antigravity project picker popup (`launch-antigravity`), `Super+M` YouTube Music popup, `Super+Shift+Esc` Screen Off submap, multi-monitor shared dynamic workspace navigation (`Super+1..0`, `Super+\` swap displays)
   - `shared-workspaces.lua`: Global shared workspaces across monitors
   - `hyprland.lua`: Floating rules (YT Music, Zenity, VTU Sync), opaque rules for ArtCraft/LightCraft/GIMP/Blender, Edge focus rules
   - `looknfeel.lua`, `input.lua`, `autostart.lua`, `hyprsunset.conf`, `xdph.conf`, `monitors.lua.example`
2. **Omarchy Config (`config/omarchy/`):**
   - `shell.json` bar layout, `shell.toml`, `omarchy-menu.jsonc`, `defaults/` (`agy`, `voxtype`), `branding/`, `hooks/`, `themes/ydoucare`, `themes/lightcraft`
3. **Plugins:**
   - **Standalone repo:** `ydoucare.yt-music` ([omarchy-plugin-yt-music](https://github.com/quantum0909/omarchy-plugin-yt-music))
   - **Bundled plugins (`plugins/`):** 18 custom/cloned plugins (`omarchy.background`, `apps-refresh`, `audio`, `audio-switch`, `bar`, `bg-reaper`, `docker-toggle`, `figma-fonthelper`, `mathfix`, `net-speed`, `orca-chat`, `push-queue`, `screen-off`, `sys-usage`, `vtu-sync`, `wallpaper-control`, `youtube-toggle`, `ytmusic-toggle`)
   - **Third-party links:** `asdfsnlr/omantigravity`, `gokivego/omarchy-antigravity-usage`
4. **Custom Scripts (`bin/`):**
   - `launch-antigravity`, `omarchy-agent`, `omarchy-push-repo`, `omarchy-sync-appimages`, `omarchy-audio-switch`, `hypr-monitor-watcher`, `fast-webapp`, `bg-reaper`, `btop-toggle`, `docker-toggle`, `obsidian-mathfix`, `screen-off`, `sys-stat`, `wallpaper-cycler`, `yt-toggle`, `ytm-*`, etc.
5. **Terminals & Gemini CLI (`config/terminals/`, `config/gemini/`, `config/bashrc.append`):**
   - `starship.toml`, `alacritty`, `ghostty`, `kitty`, `btop`, `GEMINI.md`, `agents/` (`primary`, etc.), `hooks/`, `mcp_config.json`
6. **Skills & Packages:**
   - Upstream skill links in [`skills-specs.tsv`](skills-specs.tsv) + GSD (`get-shit-done-cc`) + 33 standalone skills in [`skills/`](skills/)
   - Package snapshots in [`packages-pacman.txt`](packages-pacman.txt) and [`packages-aur.txt`](packages-aur.txt)
