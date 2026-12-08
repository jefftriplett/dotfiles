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

-- Hold hyper+/ to show every hotkey with its description
hs.hotkey.showHotkeys(hyper, '/')
