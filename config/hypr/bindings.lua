-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- YouTube Music dropdown popup toggle
o.bind("SUPER + M", "YouTube Music Popup", "__HOME__/.local/bin/ytm-toggle")

-- Wake display immediately when laptop lid is opened
o.bind("switch:off:Lid Switch", "Wake display on lid open", "omarchy-system-wake", { locked = true })

-- Antigravity Interactive Project Launcher (opens folder picker popup, cds to folder, launches agy)
hl.unbind("SUPER + SHIFT + CTRL + A")
o.bind("SUPER + SHIFT + CTRL + A", "Antigravity Project Picker", "__HOME__/.local/bin/launch-antigravity")

-- Screen Off mode: turns off display, ignores mouse wiggle, and wakes ONLY on Escape, Return, or Super+Shift+Esc.
function omarchy_screen_off_wake()
  hl.dispatch(hl.dsp.dpms({ action = "enable" }))
  hl.config({
    misc = {
      mouse_move_enables_dpms = true,
      key_press_enables_dpms = true,
    },
  })
  hl.dispatch(hl.dsp.submap("reset"))
end

function omarchy_screen_off_activate()
  hl.config({
    misc = {
      mouse_move_enables_dpms = false,
      key_press_enables_dpms = false,
    },
  })
  hl.dispatch(hl.dsp.submap("screen_off"))
  hl.dispatch(hl.dsp.dpms({ action = "disable" }))
end

hl.define_submap("screen_off", function()
  hl.bind("Escape", omarchy_screen_off_wake, { locked = true })
  hl.bind("Return", omarchy_screen_off_wake, { locked = true })
  hl.bind("KP_Enter", omarchy_screen_off_wake, { locked = true })
  hl.bind("SUPER + SHIFT + ESCAPE", omarchy_screen_off_wake, { locked = true })
end)

hl.on("layer.opened", function(layer)
  if layer.namespace == "lock" or layer.namespace == "omarchy.lock" then
    if hl.get_current_submap() == "screen_off" then
      omarchy_screen_off_wake()
    end
  end
end)

hl.on("config.reloaded", function()
  if hl.get_current_submap() == "screen_off" then
    omarchy_screen_off_wake()
  end
end)

o.bind("SUPER + SHIFT + ESCAPE", "Turn off screen (wakes on Escape or Enter only)", "__HOME__/.local/bin/screen-off")

-- Multi-Monitor Dynamic Workspace Navigation:
-- Automatically pull target workspace to the active monitor if it resides on another screen.
for workspace = 1, 10 do
  local key = "code:" .. tostring(workspace + 9)
  hl.unbind("SUPER + " .. key)
  o.bind("SUPER + " .. key, "Switch or pull workspace " .. workspace .. " to active monitor", o.workspaces.focus(workspace))
  hl.unbind("SUPER + SHIFT + " .. key)
  o.bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. workspace, o.workspaces.move_window(workspace))
  hl.unbind("SUPER + SHIFT + ALT + " .. key)
  o.bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. workspace, o.workspaces.move_window(workspace, false))
end

-- Swap workspaces between active monitor and secondary monitor instantly
local function swap_active_workspaces()
  local cur_mon = hl.get_active_monitor()
  local monitors = hl.get_monitors()
  if #monitors < 2 then
    return
  end
  local target_mon = nil
  for _, m in ipairs(monitors) do
    if cur_mon and m.name ~= cur_mon.name then
      target_mon = m.name
      break
    end
  end
  if cur_mon and target_mon then
    hl.dispatch(hl.dsp.workspace.swap_monitors({ monitor1 = cur_mon.name, monitor2 = target_mon }))
  else
    hl.dispatch(hl.dsp.workspace.swap_monitors({ monitor1 = monitors[1].name, monitor2 = monitors[2].name }))
  end
end

-- Fast hotkey to swap workspaces between displays
o.bind("SUPER + BACKSLASH", "Swap active workspaces between monitors", swap_active_workspaces)


-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end
