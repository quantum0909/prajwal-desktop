# Phases — `prajwal-desktop`

## Phase 1: Cleanup & Consolidation
- [x] Audit installed plugins, scripts, Hyprland/Omarchy configs, and skills
- [x] Delete 18 redundant GitHub plugin repos (`cleanup-old-repos.sh --only-ytmusic`)
- [x] Bundle 18 custom/cloned plugins into `plugins/` and keep `omarchy-plugin-yt-music` standalone
- [x] Remove `davedes.omcontrol` (`Davedes83/OmaControl`) locally and from `install.sh`

## Phase 2: Portable Desktop Bundle & Verification
- [x] Add `config/hypr/`, `config/omarchy/`, `config/terminals/`, `config/gemini/`, `config/bashrc.append`
- [x] Template `/home/ydoucare` -> `__HOME__` across all files
- [x] Map upstream skill packs in `skills-specs.tsv` + GSD (`npx get-shit-done-cc`) + 33 standalone skills
- [x] Verify `bash -n install.sh` and `./install.sh --dry-run` exit `0`

## Phase 3: Release & Export
- [x] Commit and push `prajwal-desktop` to `quantum0909/prajwal-desktop`
- [ ] Run `/cli-skills:final` if exporting a spec-free release
