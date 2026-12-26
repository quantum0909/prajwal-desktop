# Memory — `prajwal-desktop`

## Active State
- **Phase:** Phase 3 (Release & Export)
- **Last Done:** Synced and pushed all live changes including new plugins (`ydoucare.ai-launcher`, `ydoucare.tg-sync`), `bin/omarchy-ai-launcher`, updated `bin/launch-antigravity`, `bin/omarchy-sync-appimages`, `config/hypr/bindings.lua`, `config/hypr/shared-workspaces.lua`, `config/omarchy/shell.json`, and package snapshots. Hardened `bin/prajwal-desktop-sync` to skip `/usr/share/` vendor plugin symlinks (excluded `io.voxtype.settings`).
- **Next Active:** Run `prajwal-desktop-sync --push` whenever you change plugins, skills, or configs, or run `/cli-skills:final` to purge `spec/` and `GEMINI.md` for a clean export.

## Key Decisions
- Kept `omarchy-plugin-yt-music` as the only standalone custom plugin repo; bundled all 18 other custom/cloned plugins in `plugins/`.
- Deleted 18 redundant plugin repos on GitHub (`--only-ytmusic`).
- Linked 13 upstream skill packs via `skills-specs.tsv` + GSD via `npx get-shit-done-cc`, keeping 33 standalone skills in `skills/`.
- Excluded 128 MB of extra `lightcraft` wallpapers (kept active `DSC08631.jpg`) and `target/`/`node_modules/`/`*.bak.*`.
