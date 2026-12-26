-- Shared dynamic workspaces across monitors (overrides Omarchy 4.5 per-monitor blocks)
require("default.hypr.helpers")
local paths = require("default.hypr.paths")

o = o or {}
o.bind_expressions = o.bind_expressions or {}

local SLOTS = 10
local STATE_DIR = paths.state_home .. "/omarchy"
local STATE_FILE = STATE_DIR .. "/monitor-workspaces"
local MERGED_FILE = STATE_DIR .. "/monitor-workspaces-merged"

local M = { slots = SLOTS }

local function target_monitor(name)
  if name and name ~= "" then
    return hl.get_monitor(name)
  end
  return hl.get_active_monitor()
end

local function action(fn, expression)
  if o and o.bind_expressions then
    o.bind_expressions[fn] = expression
  end
  return fn
end

local function literal(value)
  if value == nil then
    return "nil"
  end
  return string.format("%q", value)
end

-- Focus workspace on monitor (active monitor unless named).
-- Dynamically pulls the workspace over if it is currently displayed on another screen.
function M.focus(slot, monitor_name)
  return action(function()
    local monitor = target_monitor(monitor_name)
    if not monitor then
      return
    end

    local target_str = tostring(slot)
    local ws = hl.get_workspace(target_str)

    -- If workspace is currently on another monitor, move it to the requested monitor
    if ws and ws.monitor and ws.monitor.name ~= monitor.name then
      hl.dispatch(hl.dsp.workspace.move({ workspace = target_str, monitor = monitor.name }))
    end

    if not monitor.focused then
      hl.dispatch(hl.dsp.focus({ monitor = monitor.name }))
    end

    hl.dispatch(hl.dsp.focus({ workspace = target_str }))
  end, "o.workspaces.focus(" .. slot .. (monitor_name and ", " .. literal(monitor_name) or "") .. ")")
end

-- Move active window to workspace `slot`
function M.move_window(slot, follow)
  return action(function()
    local window = hl.get_active_window()
    if not window then
      return
    end

    local target_str = tostring(slot)
    hl.dispatch(hl.dsp.window.move({
      workspace = target_str,
      follow = follow ~= false,
      window = "address:" .. window.address,
    }))
  end, "o.workspaces.move_window(" .. slot .. (follow == false and ", false" or "") .. ")")
end

-- Move active workspace to monitor in direction (l/r/u/d)
function M.move_to_monitor(direction)
  return action(function()
    local target = hl.get_monitor(direction)
    if target then
      hl.dispatch(hl.dsp.workspace.move({ monitor = target.name }))
    end
  end, "o.workspaces.move_to_monitor(" .. literal(direction) .. ")")
end

-- Move focused window onto monitor in direction
function M.move_window_to_monitor(direction)
  return action(function()
    local target = hl.get_monitor(direction)
    if target then
      hl.dispatch(hl.dsp.window.move({ monitor = target.name }))
    end
  end, "o.workspaces.move_window_to_monitor(" .. literal(direction) .. ")")
end

-- Workspace ID is global 1:1 with slot
function M.workspace_id(monitor, slot)
  return tonumber(slot) or 1
end

local current_identities = {}

-- Each connected monitor's identity, keyed by connector, for settings that
-- belong to the physical monitor rather than the port (see monitor-settings).
function M.identities()
  local monitors = {}
  for _, monitor in ipairs(hl.get_monitors()) do
    if not monitor.is_mirror then
      monitors[#monitors + 1] = monitor
    end
  end

  local identities = {}
  local taken = {}

  local function described(monitor)
    local description = monitor.description or ""
    return description ~= "" and description or monitor.name
  end

  for _, monitor in ipairs(monitors) do
    local identity = current_identities[monitor.name]
    if identity and not taken[identity] and identity:gsub(" #%d+$", "") == described(monitor) then
      identities[monitor.name] = identity
      taken[identity] = true
    end
  end

  table.sort(monitors, function(left, right) return left.name < right.name end)

  for _, monitor in ipairs(monitors) do
    if not identities[monitor.name] then
      local identity = described(monitor)
      local count = 1
      while taken[identity] do
        count = count + 1
        identity = described(monitor) .. " #" .. count
      end
      identities[monitor.name] = identity
      taken[identity] = true
    end
  end

  current_identities = identities
  return identities
end

-- Keep all monitors in block 0 so any status bar widget or tool sees shared workspaces
function M.reconcile()
  local lines = {}
  for _, mon in ipairs(hl.get_monitors()) do
    local desc = mon.description or mon.name
    lines[#lines + 1] = "0\t" .. mon.name .. "\t" .. desc
  end

  local file = io.open(STATE_FILE, "w")
  if not file then
    os.execute("mkdir -p " .. o.shell_quote(STATE_DIR))
    file = io.open(STATE_FILE, "w")
  end

  if file then
    file:write(table.concat(lines, "\n") .. "\n")
    file:close()
  end

  os.remove(MERGED_FILE)
end

hl.on("hyprland.start", M.reconcile)
hl.on("config.reloaded", M.reconcile)
hl.on("monitor.added", M.reconcile)
hl.on("monitor.removed", function()
  hl.timer(M.reconcile, { type = "oneshot", timeout = 1 })
end)

M.reconcile()

o.workspaces = M

return M
