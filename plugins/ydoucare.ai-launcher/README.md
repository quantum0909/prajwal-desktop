# Omarchy AI Launcher

An Omarchy bar plugin that keeps the project-first workflow:

1. Pick a project folder.
2. Choose `Desktop app` or `CLI agent`.
3. Choose one of the installed AI tools.
4. Launch it in that project folder.

The lists are discovered at launch time. Desktop apps come from the user's and
system `.desktop` files. CLI agents come from Omarchy's `omarchy-agent-*.desktop`
entries and are shown only when their command is installed.

## Local install

This repo is already structured as an Omarchy plugin. To install the local copy:

```bash
omarchy plugin validate __HOME__/Work/omarchy-ai-launcher
mkdir -p ~/.config/omarchy/plugins/ydoucare.ai-launcher
cp -a __HOME__/Work/omarchy-ai-launcher/. ~/.config/omarchy/plugins/ydoucare.ai-launcher/
omarchy plugin validate ~/.config/omarchy/plugins/ydoucare.ai-launcher
omarchy bar put ydoucare.ai-launcher --section right
omarchy-shell shell reloadPlugins
```

The bar widget runs the copy inside its own plugin directory, so the published
plugin does not depend on a hard-coded home directory. The existing
`Super+Ctrl+Shift+A` shortcut is also kept working through the same launcher
logic at `~/.local/bin/omarchy-ai-launcher`.

## Commands used

For a CLI selection named `<agent>` the launcher changes to the selected folder
and runs:

```bash
/usr/bin/omarchy-agent --agent <agent> --app-id=org.omarchy.<agent>
```

For a desktop selection it changes to the folder and runs:

```bash
gio launch <desktop-entry> <project-folder>
```

The system Omarchy dispatcher is used explicitly because a user-local wrapper
may have different flags.

## Publish/upload

Omarchy third-party plugins are distributed as public Git repositories with
`manifest.json` at the repository root. Create a public repository, push this
folder, then install it by URL:

```bash
git init
git add .
git commit -m "Create Omarchy AI Launcher plugin"
gh repo create omarchy-ai-launcher --public --source=. --remote=origin --push

omarchy plugin add https://github.com/<github-user>/omarchy-ai-launcher.git --enable
omarchy bar put ydoucare.ai-launcher --section right
```

The `gh repo create` command is intentionally documented but not run here: no
GitHub account or destination repository was specified. After publishing, the
plugin can also be submitted to the Omarchy plugin index if desired.

## Research and safety

The Omarchy plugin and agent-dispatcher documentation used for this project was
retrieved with Scrapling's AI-targeted extractor from the official Omarchy
repository. The captured notes and source links are in
[`docs/agent-sources.md`](docs/agent-sources.md).

The launcher does not fetch or execute downloaded agent code. It reads local
desktop metadata, passes the selected project path as an argument, and uses
Omarchy's normal agent dispatcher.
