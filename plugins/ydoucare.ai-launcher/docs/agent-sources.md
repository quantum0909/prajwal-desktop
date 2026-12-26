# Agent discovery and launch notes

This document records the sources and compatibility decisions behind the
launcher. The official Omarchy pages were fetched with Scrapling's
AI-targeted extractor, then compared with the installed local files.

## Official Omarchy sources

- [Omarchy shell-plugin manual](https://github.com/omacom/omarchy/blob/quattro/manual/46-shell-plugins.md)
- [Omarchy agent dispatcher](https://github.com/omacom/omarchy/blob/quattro/bin/omarchy-agent)
- [Omarchy repository](https://github.com/omacom/omarchy/tree/quattro)

The plugin manual describes a third-party plugin as a public Git repository with
`manifest.json` at its root. The normal lifecycle is:

```text
omarchy plugin validate <folder>
omarchy plugin add <git-url> --enable
omarchy plugin update <id>
omarchy plugin remove <id>
```

The upstream dispatcher currently documents agent-specific launch flags such as
`--agent`, `--app-id`, `--cli`, `--gui`, and `--dir`. This machine's installed
dispatcher supports `--agent` and `--app-id`, but not the newer directory flag,
so this launcher changes directory first for compatibility.

## Local discovery sources

The launcher deliberately reads these local sources each time it opens:

| Purpose | Source |
| --- | --- |
| Desktop app choices | `~/.local/share/applications/*.desktop` and `/usr/share/applications/*.desktop` |
| CLI agent names and IDs | `omarchy-agent-*.desktop` in the user and Omarchy default application directories |
| Installed check | `omarchy-cmd-missing <agent>` / the command on `PATH` |
| Launch implementation | `/usr/bin/omarchy-agent` |

The current installed CLI list is therefore not hard-coded. It changes as the
user installs or removes agents. The initial check found Antigravity (`agy`),
Codex (`codex`), Freebuff (`freebuff`), GitHub Copilot (`copilot`), Kimi
(`kimi`), OpenCode (`opencode`), Pi (`pi`), and Qwen Code (`qwen`). Muse Code
was present in Omarchy's default desktop metadata, but its `muse` command was
missing. Invoking the normal Omarchy Muse launcher from `__HOME__/Work`
completed the `muse-code` package install; Muse Code now appears dynamically in
the list and is running from that folder.

## Launch map

For a selected CLI agent ID, the launcher runs:

```bash
cd -- <selected-project-folder>
/usr/bin/omarchy-agent --agent <agent-id> --app-id=org.omarchy.<agent-id>
```

For a selected desktop entry, it runs:

```bash
cd -- <selected-project-folder>
gio launch <selected-desktop-file> <selected-project-folder>
```

No `eval` is used, and desktop metadata is used only to identify a `.desktop`
file; its `Exec=` text is not interpreted by this plugin.
