# Memory — `prajwal-desktop`

## Active State
- **Phase:** Phase 3 (Release & Export)
- **Last Done:** Committed and pushed `prajwal-desktop-sync` and synced changes (`shell.json`, `gemini-skill`, `ydoucare.push-queue` removal) to `quantum0909/prajwal-desktop`.
- **Next Active:** Run `prajwal-desktop-sync --push` whenever you change plugins, skills, or configs.

## Key Decisions
- Kept `omarchy-plugin-yt-music` as the only standalone custom plugin repo; bundled all 18 other custom/cloned plugins in `plugins/`.
- Deleted 18 redundant plugin repos on GitHub (`--only-ytmusic`).
- Linked 13 upstream skill packs via `skills-specs.tsv` + GSD via `npx get-shit-done-cc`, keeping 33 standalone skills in `skills/`.
- Excluded 128 MB of extra `lightcraft` wallpapers (kept active `DSC08631.jpg`) and `target/`/`node_modules/`/`*.bak.*`.
