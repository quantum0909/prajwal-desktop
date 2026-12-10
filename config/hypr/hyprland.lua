-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Enable shared dynamic workspaces across monitors (overrides Omarchy 4.5 per-monitor blocks)
local shared_workspaces = require("hypr.shared-workspaces")
package.loaded["default.hypr.monitor-workspaces"] = shared_workspaces

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- YouTube Music dropdown popup widget rules (floating popup, never fullscreen, always resizable)
o.window("com.github.th-ch.youtube-music", {
  float = true,
  workspace = "special:music silent",
  opacity = "1.0 1.0",
  center = true,
  size = "1050 680",
  suppress_event = "fullscreen maximize",
})

-- Zenity folder selection dialog popup (floating, centered)
o.window("^([zZ]enity)$", {
  float = true,
  center = true,
})

-- VTU Phone Sync widget (floating, centered popup)
o.window("com.vtu.sync", {
  float = true,
  center = true,
  size = "380 460",
})

-- Prevent YouTube / Edge from stealing focus or warping cursor during media playback
o.window("^(msedge.*)$", {
  focus_on_activate = false,
})

-- Creative & Editing Apps (ArtCraft suite, LightCraft, GIMP, Blender, etc.):
-- Eliminate all transparency (force 100% solid opacity + opaque surface) for distraction-free, color-accurate editing
o.window("^(ai\\.storyteller\\..*|.*[aA]rt[cC]raft.*|.*[lL]ight[cC]raft.*|.*[pP]hoto[cC]raft.*|.*[fF]ilm[cC]raft.*|[gG][iI][mM][pP].*|[bB]lender.*)$", {
  tag = "-default-opacity",
  opacity = "1.0 1.0",
  opaque = true,
})
o.window({ title = "^(.*[aA]rt[cC]raft.*|.*[lL]ight[cC]raft.*|.*[pP]hoto[cC]raft.*|.*[fF]ilm[cC]raft.*|[gG][iI][mM][pP].*|[bB]lender.*)$" }, {
  tag = "-default-opacity",
  opacity = "1.0 1.0",
  opaque = true,
})



