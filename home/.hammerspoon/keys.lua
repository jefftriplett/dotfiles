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
--
-- The sheet is an hs.canvas panel in Dracula colors, centered on the
-- screen. It groups the hotkeys into Apps, Windows, and Hammerspoon.
local cheatSheet = nil
local cheatSheetCloser = nil

local dracula = {
    background = { hex = '#282a36' },
    currentLine = { hex = '#44475a' },
    foreground = { hex = '#f8f8f2' },
    comment = { hex = '#6272a4' },
    cyan = { hex = '#8be9fd' },
    pink = { hex = '#ff79c6' },
    purple = { hex = '#bd93f9' },
}

-- Show modifiers in the macOS order (⌃⌥⇧⌘) and key names as symbols
local modifierOrder = { '⌃', '⌥', '⇧', '⌘' }
local keySymbols = {
    LEFT = '←', RIGHT = '→', UP = '↑', DOWN = '↓',
    RETURN = '↩', SPACE = '␣', TAB = '⇥', ESCAPE = '⎋', DELETE = '⌫',
}

local function splitKeys(keys)
    local mods = ''
    for _, m in ipairs(modifierOrder) do
        if keys:find(m, 1, true) then
            mods = mods .. m
            keys = keys:gsub(m, '')
        end
    end
    return mods, keySymbols[keys] or keys
end

-- Put each hotkey in a section by its description
local function sectionFor(description)
    if description:match('^Toggle ') then
        return 'Apps', description:gsub('^Toggle ', '')
    end
    local lower = description:lower()
    for _, word in ipairs({ 'window', 'display', 'layout', 'grid', 'hint' }) do
        if lower:find(word, 1, true) and not lower:find('console', 1, true) then
            return 'Windows', description
        end
    end
    return 'Hammerspoon', description
end

local function hideCheatSheet()
    if cheatSheetCloser then
        cheatSheetCloser:stop()
        cheatSheetCloser = nil
    end
    if cheatSheet then
        cheatSheet:delete(0.1)
        cheatSheet = nil
    end
end

local function showCheatSheet()
    hideCheatSheet()

    local sections = { Apps = {}, Windows = {}, Hammerspoon = {} }
    for _, hk in ipairs(hs.hotkey.getHotkeys()) do
        local keys, description = hk.msg:match('^(.-): (.*)$')
        local section, label = sectionFor(description or hk.msg)
        local mods, key = splitKeys(keys or '')
        table.insert(sections[section], { mods = mods, key = key, label = label })
    end
    for _, rows in pairs(sections) do
        table.sort(rows, function(a, b) return a.label < b.label end)
    end
    local columns = {
        { 'Windows' },
        { 'Apps', 'Hammerspoon' },
    }

    local systemFont = hs.styledtext.defaultFonts.system.name
    local keyStyle = { font = { name = 'Menlo', size = 21 }, color = dracula.foreground }
    local keyBoldStyle = { font = { name = 'Menlo-Bold', size = 21 }, color = dracula.pink }
    local labelStyle = { font = { name = systemFont, size = 22 }, color = dracula.foreground }

    -- Size the key caps and labels to the widest one
    local capPad, maxKeyW, maxLabelW = 11, 0, 0
    for _, rows in pairs(sections) do
        for _, row in ipairs(rows) do
            row.cap = hs.styledtext.new(row.mods .. ' ', keyStyle) .. hs.styledtext.new(row.key, keyBoldStyle)
            row.text = hs.styledtext.new(row.label, labelStyle)
            maxKeyW = math.max(maxKeyW, hs.drawing.getTextDrawingSize(row.cap).w)
            maxLabelW = math.max(maxLabelW, hs.drawing.getTextDrawingSize(row.text).w)
        end
    end

    local pad, titleH, sectionH, rowH, footerH = 36, 54, 40, 40, 42
    local capW = math.ceil(maxKeyW) + capPad * 2
    local gap, columnGap, sectionGap = 18, 44, 20
    local labelW = math.ceil(maxLabelW) + 4
    local columnW = capW + gap + labelW

    local columnHeights = {}
    for i, names in ipairs(columns) do
        local h = 0
        for _, name in ipairs(names) do
            if #sections[name] > 0 then
                h = h + sectionH + #sections[name] * rowH + sectionGap
            end
        end
        columnHeights[i] = h
    end
    local width = pad * 2 + columnW * #columns + columnGap * (#columns - 1)
    local height = pad + titleH + math.max(table.unpack(columnHeights)) - sectionGap + footerH + pad

    local screenFrame = hs.screen.mainScreen():fullFrame()
    local canvas = hs.canvas.new({
        x = screenFrame.x + (screenFrame.w - width) / 2,
        y = screenFrame.y + math.max(0, (screenFrame.h - height) / 2),
        w = width,
        h = height,
    })
    canvas:level(hs.canvas.windowLevels.overlay)
    canvas:behavior({ 'canJoinAllSpaces', 'transient' })

    canvas:appendElements({
        type = 'rectangle',
        action = 'strokeAndFill',
        fillColor = dracula.background,
        strokeColor = dracula.currentLine,
        strokeWidth = 1,
        roundedRectRadii = { xRadius = 16, yRadius = 16 },
        shadow = { blurRadius = 24, color = { black = 1, alpha = 0.5 }, offset = { h = -6, w = 0 } },
        withShadow = true,
    }, {
        type = 'text',
        frame = { x = pad, y = pad - 4, w = width - pad * 2, h = titleH },
        text = hs.styledtext.new('Hotkeys', {
            font = { name = systemFont, size = 34 },
            color = dracula.purple,
        }),
    }, {
        type = 'text',
        frame = { x = pad, y = pad + 13, w = width - pad * 2, h = titleH },
        text = hs.styledtext.new('hyper = ⌃⌥⌘', {
            font = { name = 'Menlo', size = 16 },
            color = dracula.comment,
            paragraphStyle = { alignment = 'right' },
        }),
    })

    for i, names in ipairs(columns) do
        local x = pad + (i - 1) * (columnW + columnGap)
        local y = pad + titleH
        for _, name in ipairs(names) do
            local rows = sections[name]
            if #rows > 0 then
                canvas:appendElements({
                    type = 'text',
                    frame = { x = x, y = y + 6, w = columnW, h = sectionH },
                    text = hs.styledtext.new(name:upper(), {
                        font = { name = systemFont, size = 15 },
                        color = dracula.cyan,
                        kerning = 1.5,
                    }),
                })
                y = y + sectionH
                for _, row in ipairs(rows) do
                    canvas:appendElements({
                        type = 'rectangle',
                        action = 'fill',
                        fillColor = dracula.currentLine,
                        roundedRectRadii = { xRadius = 7, yRadius = 7 },
                        frame = { x = x, y = y + 4, w = capW, h = rowH - 8 },
                    }, {
                        type = 'text',
                        frame = { x = x + capPad, y = y + 8, w = capW - capPad, h = rowH - 4 },
                        text = row.cap,
                    }, {
                        type = 'text',
                        frame = { x = x + capW + gap, y = y + 7, w = labelW, h = rowH - 4 },
                        text = row.text,
                    })
                    y = y + rowH
                end
                y = y + sectionGap
            end
        end
    end

    canvas:appendElements({
        type = 'text',
        frame = { x = pad, y = height - pad - 20, w = width - pad * 2, h = 24 },
        text = hs.styledtext.new('Press any key to close', {
            font = { name = systemFont, size = 16 },
            color = dracula.comment,
            paragraphStyle = { alignment = 'center' },
        }),
    })

    cheatSheet = canvas:show(0.1)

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
