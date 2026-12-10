# Rules — `prajwal-desktop`

1. **Zero hardcoded user paths:** Never commit `/home/ydoucare`; always template as `__HOME__` and expand via `install_templated_file`.
2. **No secrets:** Never include tokens, credentials, `oauth_creds.json`, or private SSH/API keys.
3. **No `.bak.*` or build artifacts:** Exclude `*.bak.*`, `.git`, `target/`, `node_modules/`, `__pycache__/`, and oversized (>15 MB) unused wallpapers.
4. **Non-destructive installs:** Always run `backup_if_exists` before overwriting existing user configs (`shell.json`, `hypr/*.lua`, `GEMINI.md`, `mcp_config.json`).
5. **Verify before push:** `bash -n install.sh`, `./install.sh --dry-run` (exit 0), and `grep -rn "/home/ydoucare" config bin plugins` (0 matches).
6. **Push policy:** Only commit/push when the user explicitly confirms or clicks Push in Repo Push Queue.
