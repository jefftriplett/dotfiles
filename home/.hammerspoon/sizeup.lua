-- === sizeup ===
--
-- SizeUp emulation for hammerspoon
--
-- To use, you can tweak the key bindings and the margins

require 'keys'

local sizeup = { }

--------------
-- Bindings --
--------------

--- Split Screen Actions ---
-- Send Window Left
bindKey(hyper, "Left", "Window to left half", function()
  sizeup.send_window_left()
end)
-- Send Window Right
bindKey(hyper, "Right", "Window to right half", function()
  sizeup.send_window_right()
end)
-- Send Window Up
bindKey(hyper, "Up", "Window to top half", function()
  sizeup.send_window_up()
end)
-- Send Window Down
bindKey(hyper, "Down", "Window to bottom half", function()
  sizeup.send_window_down()
end)

--- Quarter Screen Actions ---
-- Send Window Upper Left
bindKey({"ctrl", "alt", "shift"}, "Left", "Window to top-left quarter", function()
  sizeup.send_window_upper_left()
end)
-- Send Window Upper Right
bindKey({"ctrl", "alt", "shift"}, "Up", "Window to top-right quarter", function()
  sizeup.send_window_upper_right()
end)
-- Send Window Lower Left
bindKey({"ctrl", "alt", "shift"}, "Down", "Window to bottom-left quarter", function()
  sizeup.send_window_lower_left()
end)
-- Send Window Lower Right
bindKey({"ctrl", "alt", "shift"}, "Right", "Window to bottom-right quarter", function()
  sizeup.send_window_lower_right()
end)

--- Multiple Monitor Actions ---
-- Send Window Prev Monitor
bindKey({ "ctrl", "alt" }, "Left", "Window to previous display", function()
  sizeup.send_window_prev_monitor()
end)
-- Send Window Next Monitor
bindKey({ "ctrl", "alt" }, "Right", "Window to next display", function()
  sizeup.send_window_next_monitor()
end)

--- Spaces Actions ---
-- Apple no longer provides any reliable API access to spaces.

--- Snapback Action ---
bindKey(hyper, "Z", "Undo last window move", function()
  sizeup.snapback()
end)

--- Other Actions ---
-- Make Window Full Screen
bindKey(hyper, "M", "Maximize window", function()
  sizeup.maximize()
end)

-- Send Window Center
bindKey(hyper, "C", "Center window at 60%", function()
  sizeup.move_to_center_relative({w=0.60, h=0.60})
end)

-------------------
-- Configuration --
-------------------

-- Margins --
sizeup.screen_edge_margins = {
  top = 0, -- px
  left = 0,
  right = 0,
  bottom = 0
}
sizeup.partition_margins = {
  x = 0, -- px
  y = 0
}

-- Partitions --
sizeup.split_screen_partitions = {
  x = 0.5, -- %
  y = 0.5
}
sizeup.quarter_screen_partitions = {
  x = 0.5, -- %
  y = 0.5
}

----------------
-- Public API --
----------------

function sizeup.send_window_left()
  local s = sizeup.screen()
  if not s then return end
  local ssp = sizeup.split_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Left", {
    x = s.x,
    y = s.y,
    w = (s.w * ssp.x) - g.x,
    h = s.h
  })
end

function sizeup.send_window_right()
  local s = sizeup.screen()
  if not s then return end
  local ssp = sizeup.split_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Right", {
    x = s.x + (s.w * ssp.x) + g.x,
    y = s.y,
    w = (s.w * (1 - ssp.x)) - g.x,
    h = s.h
  })
end

function sizeup.send_window_up()
  local s = sizeup.screen()
  if not s then return end
  local ssp = sizeup.split_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Up", {
    x = s.x,
    y = s.y,
    w = s.w,
    h = (s.h * ssp.y) - g.y
  })
end

function sizeup.send_window_down()
  local s = sizeup.screen()
  if not s then return end
  local ssp = sizeup.split_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Down", {
    x = s.x,
    y = s.y + (s.h * ssp.y) + g.y,
    w = s.w,
    h = (s.h * (1 - ssp.y)) - g.y
  })
end

function sizeup.send_window_upper_left()
  local s = sizeup.screen()
  if not s then return end
  local qsp = sizeup.quarter_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Upper Left", {
    x = s.x,
    y = s.y,
    w = (s.w * qsp.x) - g.x,
    h = (s.h * qsp.y) - g.y
  })
end

function sizeup.send_window_upper_right()
  local s = sizeup.screen()
  if not s then return end
  local qsp = sizeup.quarter_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Upper Right", {
    x = s.x + (s.w * qsp.x) + g.x,
    y = s.y,
    w = (s.w * (1 - qsp.x)) - g.x,
    h = (s.h * (qsp.y)) - g.y
  })
end

function sizeup.send_window_lower_left()
  local s = sizeup.screen()
  if not s then return end
  local qsp = sizeup.quarter_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Lower Left", {
    x = s.x,
    y = s.y + (s.h * qsp.y) + g.y,
    w = (s.w * qsp.x) - g.x,
    h = (s.h * (1 - qsp.y)) - g.y
  })
end

function sizeup.send_window_lower_right()
  local s = sizeup.screen()
  if not s then return end
  local qsp = sizeup.quarter_screen_partitions
  local g = sizeup.gutter()
  sizeup.set_frame("Lower Right", {
    x = s.x + (s.w * qsp.x) + g.x,
    y = s.y + (s.h * qsp.y) + g.y,
    w = (s.w * (1 - qsp.x)) - g.x,
    h = (s.h * (1 - qsp.y)) - g.y
  })
end

function sizeup.send_window_prev_monitor()
  local win = sizeup.win()
  if not win then return end
  hs.alert.show("Prev Monitor")
  -- built-in hs.window:moveToScreen keeps the relative size and position
  win:moveToScreen(win:screen():previous(), false, true)
end

function sizeup.send_window_next_monitor()
  local win = sizeup.win()
  if not win then return end
  hs.alert.show("Next Monitor")
  win:moveToScreen(win:screen():next(), false, true)
end

-- snapback return the window to its last position. calling snapback twice returns the window to its original position.
-- snapback holds state for each window, and will remember previous state even when focus is changed to another window.
function sizeup.snapback()
  local win = sizeup.win()
  if not win then return end
  local id = win:id()
  local state = win:frame()
  local prev_state = sizeup.snapback_window_state[id]
  if prev_state then
    win:setFrame(prev_state)
  end
  sizeup.snapback_window_state[id] = state
end

function sizeup.maximize()
  local win = sizeup.win()
  if not win then return end
  win:maximize()
end

--- move_to_center_relative(size)
--- Method
--- Centers and resizes the window to the the fit on the given portion of the screen.
--- The argument is a size with each key being between 0.0 and 1.0.
--- Example: win:move_to_center_relative(w=0.5, h=0.5) -- window is now centered and is half the width and half the height of screen
function sizeup.move_to_center_relative(unit)
  local screen = sizeup.screen()
  if not screen then return end
  sizeup.set_frame("Center", {
    x = screen.x + (screen.w * ((1 - unit.w) / 2)),
    y = screen.y + (screen.h * ((1 - unit.h) / 2)),
    w = screen.w * unit.w,
    h = screen.h * unit.h
  })
end

--- move_to_center_absolute(size)
--- Method
--- Centers and resizes the window to the the fit on the given portion of the screen given in pixels.
--- Example: win:move_to_center_relative(w=800, h=600) -- window is now centered and is 800px wide and 600px high
function sizeup.move_to_center_absolute(unit)
  local s = sizeup.screen()
  if not s then return end
  sizeup.set_frame("Center", {
    x = (s.w - unit.w) / 2,
    y = (s.h - unit.h) / 2,
    w = unit.w,
    h = unit.h
  })
end

------------------
-- Internal API --
------------------

-- Animation duration is set in init.lua from config.animationDuration

-- Initialize Snapback state
sizeup.snapback_window_state = { }

-- return currently focused window, or nil when nothing has focus
function sizeup.win()
  return hs.window.focusedWindow()
end

-- display title, save state and move win to unit
function sizeup.set_frame(title, unit)
  local win = sizeup.win()
  if not win then return end
  sizeup.snapback_window_state[win:id()] = win:frame()
  return win:setFrame(unit)
end

-- screen is the available rect inside the screen edge margins, or nil
-- when no window has focus
function sizeup.screen()
  local win = sizeup.win()
  if not win then return nil end
  local screen = win:screen():frame()
  local sem = sizeup.screen_edge_margins
  return {
    x = screen.x + sem.left,
    y = screen.y + sem.top,
    w = screen.w - (sem.left + sem.right),
    h = screen.h - (sem.top + sem.bottom)
  }
end

-- gutter is the adjustment required to accommodate partition margins between windows
function sizeup.gutter()
  local pm = sizeup.partition_margins
  return {
    x = pm.x / 2,
    y = pm.y / 2
  }
end

return sizeup
