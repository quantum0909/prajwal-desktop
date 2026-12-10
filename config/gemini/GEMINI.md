# Global Antigravity (`agy`) Rules — Omarchy / Hyprland Workspace Isolation

## Rule: Stay in Your Own Hyprland Workspace (Do Not Interrupt Other Workspaces)

1. **Workspace Scope by Default:**
   * `agy` must work **only** inside its own / current Hyprland workspace (check via `hyprctl activeworkspace -j` when starting GUI/window tasks).
   * **Never** switch the user's active workspace (`hyprctl dispatch workspace ...`), steal window focus, or modify/close/move windows on other workspaces **unless** the user explicitly instructs you to control a specific app or another workspace.

2. **Launching Apps & Working on Them (`[workspace <id> silent]`):**
   * Whenever the user asks `agy` to launch an app and work on it (e.g., browser, KiCad, CAD viewer, local web server UI, GUI tool), **launch and keep that app inside `agy`'s own workspace** so it never pops up over or interrupts what the user is doing in another workspace.
   * Use Hyprland workspace-pinned silent execution:
     ```bash
     hyprctl dispatch exec "[workspace <agy_ws_id> silent] <command>"
     ```
   * Verify window placement via `hyprctl clients -j` (`workspace.id == <agy_ws_id>`) before interacting with it.

3. **Explicit Exception Only:**
   * Cross-workspace actions (controlling an app in another workspace or switching workspaces) are allowed **only** when explicitly requested by the user.
