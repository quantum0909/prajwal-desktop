# Architecture — `prajwal-desktop`

## Stack
- **OS/WM:** Arch Linux / Omarchy `4.6.0-1` + Hyprland (Lua config)
- **Shell/Widgets:** Quickshell (`omarchy-shell`), QML + JSON manifests
- **Installer:** POSIX/Bash (`install.sh`) + `sed` `__HOME__` templating + `git` + `npx`

## Directory Tree
```
prajwal-desktop/
├── install.sh              # One-command migrator (--dry-run, --with-packages, --skip-skills)
├── README.md
├── skills-specs.tsv        # 13 upstream skill repo specs (url|subpath_glob|target_name)
├── packages-pacman.txt     # Official Arch packages (pacman -Qqen)
├── packages-aur.txt        # AUR packages (pacman -Qqem)
├── bin/                    # 34 custom ~/.local/bin scripts
├── plugins/                # 18 bundled Omarchy plugins
├── skills/                 # 33 standalone skills not in upstream packs
└── config/
    ├── bashrc.append       # PATH, LIGHTCRAFT_LENSFUN_DIR, agy() wrapper
    ├── hypr/               # bindings.lua, hyprland.lua, shared-workspaces.lua, looknfeel.lua, input.lua, autostart.lua
    ├── omarchy/            # shell.json, shell.toml, omarchy-menu.jsonc, defaults/, branding/, hooks/, themes/
    ├── terminals/          # starship.toml, alacritty, ghostty, kitty, btop
    └── gemini/             # GEMINI.md, agents/, hooks/, hooks.json, mcp_config.json, skills.json
```
