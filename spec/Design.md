# Design — `prajwal-desktop`

## Desktop & Bar Layout
- **Bar (`config/omarchy/shell.json`):** `ydoucare.bar`, `position: bottom`, `background: glassy`, `omarchy-dock` visibility `off`
- **Theme:** `lightcraft` (active) + `ydoucare` custom theme & unlock screens
- **Hyprland (`config/hypr/looknfeel.lua`):** `gaps_in = 0`, `gaps_out = 0`, `rounding = 0`, animations disabled, shadow/blur disabled
- **Keybindings (`config/hypr/bindings.lua`):**
  - `SUPER + SHIFT + CTRL + A` -> `launch-antigravity` (Zenity folder picker popup)
  - `SUPER + M` -> `ytm-toggle`
  - `SUPER + SHIFT + ESCAPE` -> `screen-off`
  - `SUPER + 1..0` -> `shared-workspaces.lua` dynamic focus/pull across monitors
  - `SUPER + BACKSLASH` -> swap active workspaces between monitors
