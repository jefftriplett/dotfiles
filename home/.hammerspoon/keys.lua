----------------------
-- Define hyper key --
----------------------

hyper = {"ctrl", "alt", "cmd"}

-- Bind a hotkey with a description. The description shows in the
-- hyper+/ cheat sheet (hs.hotkey.showHotkeys) without popping an alert
-- on every press, which passing a message to hs.hotkey.bind would do.
function bindKey(mods, key, description, fn)
    local hk = hs.hotkey.bind(mods, key, fn)
    hk.msg = hk.idx .. ': ' .. description
    return hk
end

-- Press hyper+/ to show every hotkey with its description. It stays up
-- until the next key press or click, like hyper+g and hyper+. do. This
-- replaces hs.hotkey.showHotkeys, whose large text runs off a 1080-point
-- screen and which only shows while the keys are held.
local cheatSheet = nil
local cheatSheetCloser = nil

local function hideCheatSheet()
    if cheatSheetCloser then
        cheatSheetCloser:stop()
        cheatSheetCloser = nil
    end
    if cheatSheet then
        hs.alert.closeSpecific(cheatSheet)
        cheatSheet = nil
    end
end

local function showCheatSheet()
    hideCheatSheet()

    local rows = {}
    for _, hk in ipairs(hs.hotkey.getHotkeys()) do
        local keys, description = hk.msg:match('^(.-): (.*)$')
        table.insert(rows, { keys = keys or hk.msg, description = description or '' })
    end
    table.sort(rows, function(a, b) return a.description < b.description end)

    local lines = {}
    for _, row in ipairs(rows) do
        -- Pad by characters, not bytes: the modifier symbols are multibyte
        local pad = string.rep(' ', math.max(1, 10 - utf8.len(row.keys)))
        table.insert(lines, row.keys .. pad .. row.description)
    end
    table.insert(lines, '')
    table.insert(lines, 'Press any key to close')

    cheatSheet = hs.alert.show(table.concat(lines, '\n'), {
        textFont = 'Menlo',
        textSize = 13,
        radius = 8,
        padding = 14,
    }, hs.screen.mainScreen(), 'do-not-close')

    -- Close on the next key press or click, and swallow that key so it
    -- does not type into the app underneath. Ignore key repeats from
    -- still holding hyper+/.
    local types = hs.eventtap.event.types
    cheatSheetCloser = hs.eventtap.new(
        { types.keyDown, types.leftMouseDown, types.rightMouseDown },
        function(event)
            if event:getType() == types.keyDown
                and event:getProperty(hs.eventtap.event.properties.keyboardEventAutorepeat) == 1 then
                return true
            end
            hideCheatSheet()
            return event:getType() == types.keyDown
        end
    ):start()
end

bindKey(hyper, '/', 'Show all hotkeys', showCheatSheet)
