----------------------
-- Hammerspoon Init --
----------------------

-- Load required modules
local config = require('config')
local log = require('logger')
require('hs.ipc')

-- config.debug turns on debug output from the logger
if config.debug then
    log.setLevel(log.LEVELS.DEBUG)
end

-- Enable Spotlight for better app name matching
hs.application.enableSpotlightForNameSearches(true)
require('keys')
require('sizeup')
require('tabletools')
require('display_grid')

--------------------------------------------------
-- Reload at the top in case we break something --
--------------------------------------------------

-- reload script
bindKey(hyper, 'r', "Reload Hammerspoon config", function()
    hs.reload()
end)

-- Initialize animation duration
hs.window.animationDuration = config.animationDuration

---------------------
-- Initialize Grid --
---------------------

-- Initialize display variables
local display = config.displays.names

------------------------
-- Setup Default Grid --
------------------------

function setup_grid()
    log.i('Setting up window grid')

    for _, screen in ipairs(hs.screen.allScreens()) do
        local mode = screen:currentMode()
        local frame = screen:frame()
        log.i(string.format(
            'Screen: %-20s | mode=%dx%d scale=%s | frame=%dx%d',
            screen:name(),
            mode.w, mode.h, tostring(mode.scale),
            frame.w, frame.h
        ))

        local screenName = screen:name()
        local gridConfig = config.displays.grids[screenName]
        if gridConfig then
            log.d('  -> grid:', gridConfig)
        else
            gridConfig = config.displays.defaultGrid
            log.d('  -> default grid:', gridConfig)
        end
        hs.grid.setGrid(gridConfig, screen)
    end
end

-- Initialize grid
setup_grid()

----------------------
-- System Callbacks --
----------------------

function battery_changed_callback()
    if config.debug then
        log.d('Battery changed')
        log.d('  Time remaining:', hs.battery.timeRemaining())
        log.d('  Percentage:', hs.battery.percentage())
    end
end

function caffeinate_changed_callback(event_type)
    log.d('Caffeinate changed:', event_type)

    if (event_type == hs.caffeinate.watcher.screensDidSleep) then
        log.i('Screens went to sleep')
    elseif (event_type == hs.caffeinate.watcher.screensDidWake) then
        log.i('Screens woke up')
    end
end

function config_changed_callback(paths)
    log.i('Config files changed:', table.show(paths, 'paths'))
    setup_grid()
end

function screens_changed_callback()
    log.i('Screen configuration changed')
    log.d('Number of screens:', #hs.screen.allScreens())

    -- Restructure the grid
    setup_grid()

    -- Arrange apps based on available screens
    local vertical = hs.screen.find(display.display_1200x1920)
    local main = hs.screen.find(display.display_1792x1120)

    if not main then
        main = hs.screen.find(display.display_1440x900)
    end

    log.d('Main screen:', main)

    -- Build a layout with screen placeholders resolved, without
    -- mutating the config templates (they must stay reusable)
    local screens = { main = main, vertical = vertical }

    local function resolve_layout(template)
        local layout = {}
        for _, item in ipairs(template) do
            table.insert(layout, {
                item[1], item[2], screens[item[3]] or item[3],
                item[4], item[5], item[6],
            })
        end
        return layout
    end

    -- Apply the appropriate layout
    if vertical then
        log.i('Applying vertical monitor layout')
        hs.layout.apply(resolve_layout(config.layouts.vertical))
    else
        log.i('Applying default layout')
        hs.layout.apply(resolve_layout(config.layouts.default))
    end
end

function usb_changed_callback(data)
    log.d('USB device changed:', table.show(data, 'data'))
end

function wifi_changed_callback()
    log.i('WiFi changed')
    local ssid = hs.wifi.currentNetwork()
    log.d('SSID:', ssid)
end

---------------------
-- System Watchers --
---------------------

battery_watcher = hs.battery.watcher.new(battery_changed_callback):start()
caffeinate_watcher = hs.caffeinate.watcher.new(caffeinate_changed_callback):start()
config_file_watcher = hs.pathwatcher.new(os.getenv('HOME') .. '/.hammerspoon/', config_changed_callback):start()
usb_watcher = hs.usb.watcher.new(usb_changed_callback):start()
wifi_watcher = hs.wifi.watcher.new(wifi_changed_callback):start()

-- Uncomment to enable app and screen watchers if needed
-- app_watcher = hs.application.watcher.new(app_changed_callback):start()
-- screen_watcher = hs.screen.watcher.new(screens_changed_callback):start()

-- Toggle an application between being the frontmost app, and being hidden
function toggle_application(_app)
    -- _app is an app name or a bundle ID (e.g. 'com.superlogical.rex').
    -- Use a bundle ID when the name also matches helper apps.
    local isBundleID = _app:find('%.') and not _app:find(' ')
    local app = hs.application.find(_app)
    if not app then
        if isBundleID then
            hs.application.launchOrFocusByBundleID(_app)
        else
            hs.application.launchOrFocus(_app)
        end
        return
    end
    local mainwin = app:mainWindow()
    if mainwin then
        if mainwin == hs.window.focusedWindow() then
            mainwin:application():hide()
        else
            mainwin:application():activate(true)
            mainwin:application():unhide()
            mainwin:focus()
        end
    elseif isBundleID then
        -- Running with no window (e.g. Zoom in the menu bar): reopen it.
        hs.application.launchOrFocusByBundleID(_app)
    else
        hs.application.launchOrFocus(_app)
    end
end

-------------------------
-- Application Hotkeys --
-------------------------

-- show grid
bindKey(hyper, 'g', "Show window grid", hs.grid.show)

-- Display watcher status
bindKey(hyper, '0', "Log watcher status to console", function()
    log.i('Watcher Status:')
    log.i('  battery_watcher:', battery_watcher)
    log.i('  caffeinate_watcher:', caffeinate_watcher)
    log.i('  config_file_watcher:', config_file_watcher)
    log.i('  usb_watcher:', usb_watcher)
    log.i('  wifi_watcher:', wifi_watcher)
end)

bindKey(hyper, 'D', "Toggle Discord", function()
    toggle_application('Discord')
end)

bindKey(hyper, 'S', "Toggle Slack", function()
    toggle_application('Slack')
end)

bindKey(hyper, 'T', "Toggle Telegram", function()
    toggle_application('Telegram Desktop')
end)

bindKey(hyper, 'E', "Toggle Sublime Text", function()
    toggle_application('Sublime Text')
end)

bindKey(hyper, 'K', "Toggle Zed", function()
    toggle_application('Zed')
end)

bindKey(hyper, 'U', "Toggle Zoom", function()
    toggle_application('us.zoom.xos')
end)

bindKey(hyper, 'A', "Toggle Messages", function()
    toggle_application('Messages')
end)

bindKey(hyper, 'V', "Toggle Vivaldi", function()
    toggle_application('Vivaldi')
end)

bindKey(hyper, 'O', "Toggle Obsidian", function()
    toggle_application('Obsidian')
end)

bindKey(hyper, 'H', "Toggle Herdr", function()
    toggle_application('dev.herdr.app')
end)

bindKey(hyper, 'J', "Toggle Rex", function()
    toggle_application('com.superlogical.rex')
end)

bindKey(hyper, '.', "Window hints for this app", function()
    local win = hs.window.focusedWindow()
    if not win then
        hs.alert.show('No focused window')
        return
    end
    hs.hints.windowHints(win:application():allWindows())
end)

bindKey(hyper, ',', "Re-run screen layout", function()
    battery_changed_callback()
    screens_changed_callback()
end)

hs.alert.show('Config loaded')
