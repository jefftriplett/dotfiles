# Hammerspoon

[Hammerspoon][hammerspoon] handles window management, a window grid on each
display, and application toggles. The configuration lives in `home/.hammerspoon/`.

| File | Purpose |
| ---- | ------- |
| `init.lua` | Loads the modules, sets the window grid per screen, starts the system watchers, binds the application hotkeys |
| `config.lua` | Display names, window grid sizes, and application layouts |
| `keys.lua` | Defines the `hyper` modifier, the `bindKey` helper, and the <kbd>hyper</kbd> + <kbd>/</kbd> cheat sheet |
| `sizeup.lua` | Window movement hotkeys (SizeUp emulation) |
| `display_grid.lua` | Arranges the four displays on the Studio |
| `logger.lua`, `tabletools.lua` | Logging and table helpers |

Press <kbd>hyper</kbd> + <kbd>r</kbd> to reload the configuration.

Press <kbd>hyper</kbd> + <kbd>/</kbd> to show every hotkey with what it does.
The list stays up until you press any key or click. That key is swallowed, so
it does not type into the app underneath.

## Adding a hotkey

Bind hotkeys with `bindKey` from `keys.lua`, not `hs.hotkey.bind`. Its
description shows in the <kbd>hyper</kbd> + <kbd>/</kbd> list:

```lua
bindKey(hyper, 'V', "Toggle Vivaldi", function()
    toggle_application('Vivaldi')
end)
```

`toggle_application` takes an app name or a bundle ID. Use the bundle ID when
the name also matches a helper app: `Rex` also matches the Dock helper for Rex,
and `Herdr` also matches Herdr Core.

A hotkey bound with `hs.hotkey.bind` still works, but the list shows only its
keys. Passing a message to `hs.hotkey.bind` would show an alert on every press.

## Modifiers

| Name  | Key Combination                                   |
| ----- | ------------------------------------------------- |
| hyper | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>cmd</kbd> |
| meta  | <kbd>cmd</kbd> + <kbd>shift</kbd>                 |

## Window Management

| Action                    | Key Combination                                                        |
| ------------------------- | ---------------------------------------------------------------------- |
| reload config             | <kbd>hyper</kbd> + <kbd>r</kbd>                                        |
| show grid                 | <kbd>hyper</kbd> + <kbd>g</kbd>                                        |
| make full screen          | <kbd>hyper</kbd> + <kbd>m</kbd>                                        |
| center and 60%            | <kbd>hyper</kbd> + <kbd>c</kbd>                                        |
| move to left half         | <kbd>hyper</kbd> + <kbd>left</kbd>                                     |
| move to right half        | <kbd>hyper</kbd> + <kbd>right</kbd>                                    |
| move to top half          | <kbd>hyper</kbd> + <kbd>up</kbd>                                       |
| move to lower half        | <kbd>hyper</kbd> + <kbd>down</kbd>                                     |
| move to upper left (25%)  | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>shift</kbd> + <kbd>left</kbd>  |
| move to upper right (25%) | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>shift</kbd> + <kbd>up</kbd>    |
| move to lower left (25%)  | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>shift</kbd> + <kbd>down</kbd>  |
| move to lower right (25%) | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>shift</kbd> + <kbd>right</kbd> |
| move to next monitor      | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>right</kbd>                    |
| move to previous monitor  | <kbd>ctrl</kbd> + <kbd>opt</kbd> + <kbd>left</kbd>                     |

## Window Grid

<kbd>hyper</kbd> + <kbd>g</kbd> shows a grid over the screen. Click or type a
cell to move the focused window there. Each display gets its grid from
`config.displays.grids` in `config.lua`, matched by the exact screen name. A
display that is not in that list gets `config.displays.defaultGrid`, which is
3x2.

| Screen name | Grid |
| ----------- | ---- |
| `WQX DP (1)`, `WQX DP (2)` | 6x4 |
| `PM161Q B1 (1)`, `PM161Q B1 (2)` | 3x2 |
| `XREAL One` | 3x2 |
| any other display | 3x2 (default) |

To find a screen name, press <kbd>hyper</kbd> + <kbd>9</kbd> and read the
Hammerspoon console.

## Studio Display Layout

The Studio has four displays in a 2x2 layout. The Air and the Mini do not use
this layout. Do not press <kbd>hyper</kbd> + <kbd>f</kbd> on them, because
`display_grid.lua` moves their displays to the wrong positions.

| Action                               | Key Combination              |
| ------------------------------------ | ---------------------------- |
| swap the two top displays, re-apply layout | <kbd>hyper</kbd> + <kbd>f</kbd> |
| dump display configuration           | <kbd>hyper</kbd> + <kbd>9</kbd> |

The top row is two identical WQX DP panels. They report identical EDIDs, down
to the serial number, so macOS cannot tell them apart and sometimes hands their
IDs out the other way round when the displays wake from sleep. Nothing in
software can tell which physical panel is on the left, so the grid keeps the
tops in whatever order they are in, and <kbd>hyper</kbd> + <kbd>f</kbd> swaps
them when they come back reversed.

The other slots are found on every run: `PM161Q B1` is bottom-left, and
whatever display is left over, the KVM feed, is bottom-right. To re-apply the
grid without swapping, run `hs -c 'fix2x2Grid()'`.

## Application Toggle

| Action        | Key Combination              |
| ------------- | ---------------------------- |
| cmux          | <kbd>hyper</kbd> + <kbd>i</kbd> |
| Discord       | <kbd>hyper</kbd> + <kbd>d</kbd> |
| Slack         | <kbd>hyper</kbd> + <kbd>s</kbd> |
| Telegram Desktop | <kbd>hyper</kbd> + <kbd>t</kbd> |
| Sublime Text  | <kbd>hyper</kbd> + <kbd>e</kbd> |
| Tower         | <kbd>hyper</kbd> + <kbd>w</kbd> |
| Zed           | <kbd>hyper</kbd> + <kbd>x</kbd> |
| Messages      | <kbd>hyper</kbd> + <kbd>a</kbd> |
| Vivaldi       | <kbd>hyper</kbd> + <kbd>v</kbd> |
| Obsidian      | <kbd>hyper</kbd> + <kbd>o</kbd> |
| Herdr         | <kbd>hyper</kbd> + <kbd>h</kbd> |
| Rex           | <kbd>hyper</kbd> + <kbd>j</kbd> |

## Utilities

| Action                       | Key Combination              |
| ---------------------------- | ---------------------------- |
| show all hotkeys             | <kbd>hyper</kbd> + <kbd>/</kbd> |
| window hints (current app)   | <kbd>hyper</kbd> + <kbd>.</kbd> |
| battery/screen callbacks     | <kbd>hyper</kbd> + <kbd>,</kbd> |
| display watcher status       | <kbd>hyper</kbd> + <kbd>0</kbd> |

[hammerspoon]: http://www.hammerspoon.org/
