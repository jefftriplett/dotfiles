# Dotfiles Manual

These are my personal dotfiles for macOS development environments. They provide a consistent setup across machines with automated configuration.

This manual describes how the pieces fit together: the install and
update tasks, the window manager hotkeys, the tmux and cmux workflow, and
the project registry that ties the three Macs together.

The source lives at [jefftriplett/dotfiles](https://github.com/jefftriplett/dotfiles).

## Start here

| Page | Read it when |
| ---- | ------------ |
| [How the pieces fit together](overview.md) | You want to know which tool owns what |
| [Setting up a Mac](setup.md) | A fresh machine needs the whole setup |
| [Daily work](workflows.md) | You want the command for a task: open, start, list, or kill a project |
| [Maintenance](maintenance.md) | It is time to update, freeze a Brewfile, or lint |
| [Troubleshooting](troubleshooting.md) | Something answers wrong, or not at all |

The Reference section holds the full option lists for each tool.

## Key Tools

### CLI

- [agent-desktop](agent-desktop.md): Desktop automation CLI for AI agents, with a macOS sandbox
- [direnv][direnv]: Securely loads or unloads environment variables depending on the current directory
- [Homebrew][homebrew]: Package management for macOS
- [Homesick][homesick]: Manages dotfiles with Git and symlinks
- [Just](https://github.com/casey/just): 🤖 Command runner for project-specific tasks
- [Moshi](moshi.md): Remote approval daemon for AI agent hooks
- [Starship][starship]: Minimal, blazing-fast, and customizable prompt for any shell
- [ssh-clipboard](ssh-clipboard.md): One clipboard across the Macs, over ssh
- [SSH Keys](ssh-keys.md): One P-384 key per Mac, and how to add or replace one
- [voxl](voxl.md): Low-latency desktop streaming to a browser, with agent endpoints
- [wayvnc](wayvnc.md): VNC for the Beelink's Hyprland desktop, over the tailnet

### GUI

- [Alfred][alfred]: Productivity tool with [Alfred Powerpack][alfred-powerpack]; workflows and backups in [Alfred](alfred.md)
- [Hammerspoon][hammerspoon]: macOS automation tool (tiling windows manager)

### Hardware

- [Elgato Stream Deck](stream-deck.md): Programmable buttons for lights, media, and shortcuts

### Python Environment

- [pip][pip]: PyPA recommended tool for installing Python packages
- [uv][uv]: Fast Python package installer and resolver, written in Rust

## Repository Layout

- `home/`: dotfiles (Brewfile, shell config, app config)
- `home/bin/`: standalone scripts, symlinked onto `$PATH` as `~/bin`
- `home/.justfiles/`: just submodules for task groups
- `blood/`: one Blood package for each compiled tool (`projects`, `homesick-new`); `just blood-install` puts them in `~/.local/bin`
- `scripts/`: README generation helpers

- `docs/`: this manual, built with [Zensical](https://zensical.org/)

## Theme

[Dracula][dracula] is the official theme across every machine. Any app that
offers it gets it. Some of the configuration lives in this repository, the rest
is set inside each app.

| App | Where Dracula is configured |
| --- | --------------------------- |
| [Alfred](https://draculatheme.com/alfred) | Theme imported into Alfred preferences |
| [cmux](https://cmuxthemes.com/themes/dracula/) | Inherits `theme = dracula` from the Ghostty config; `cmux themes list` should name that file as its source |
| [Ghostty](https://draculatheme.com/ghostty) | `home/.config/ghostty/config` and the `dracula` palette file next to it |
| Herdr | `herdr-app/themes/dracula.json`, linked into `~/.config/herdr-app/themes/` (see [Linking the mods](herdr.md#linking-the-mods)); `"theme": "dracula"` in `~/.config/herdr-app/settings.json` on each Mac |
| [Obsidian](https://draculatheme.com/obsidian) | Set per vault in the appearance settings |
| [Rex](rex.md#theme-and-font) | Imported from Ghostty's `Dracula` theme file, set by hand on each Mac |
| [Slack](https://draculatheme.com/slack) | Set in the app |
| [Starship](https://draculatheme.com/starship) | Dracula hex colors in `home/.config/starship.toml` |
| [Sublime Text](https://draculatheme.com/sublime) | `home/.config/sublime-text/`, color scheme and Package Control entry |
| [Telegram](https://draculatheme.com/telegram) | Set in the app |
| [tmux](https://draculatheme.com/tmux) | `home/.tmux.conf`, the `dracula/tmux` plugin and the status bar colors |
| [Vivaldi](https://draculatheme.com/vivaldi) | Set in the browser |
| [Zed](https://draculatheme.com/zed) | `home/.config/zed/themes/dracula.json`; select it in the Zed theme setting |
| Zensical | `docs/stylesheets/dracula.css`, selected as the dark scheme in `zensical.toml`; the [MkDocs theme](https://draculatheme.com/mkdocs) is the nearest upstream, since Zensical grew out of Material for MkDocs |

cmux is built on Ghostty and reads `~/.config/ghostty/config`, so the one `theme = dracula`
line covers both terminals. `cmux themes set` writes an override into cmux's own
Application Support folder that shadows that line on one Mac; `cmux themes clear` removes
it. The [cmux Dracula theme](https://cmuxthemes.com/themes/dracula/) page shows the same
`cmux themes set --dark "Dracula"` command, which is not needed here.

## Inspiration / Thank you!

- [The Geeky Way: What are dotfiles?](http://www.thegeekyway.com/what-are-dotfiles/)
- https://github.com/epicserve/dotfiles
- https://github.com/geerlingguy/mac-dev-playbook
- https://github.com/JohnColvin/.maid/blob/master/rules.rb
- https://github.com/mathiasbynens/dotfiles/blob/master/.osx
- [macOS defaults](https://macos-defaults.com): a catalog of `defaults write` keys, with what each one changes
- https://github.com/mitchty/src/blob/master/dotfiles/maid/rules.rb
- http://blog.palcu.ro/2014/06/dotfiles-and-dev-tools-provisioned-by.html

[alfred-powerpack]: https://www.alfredapp.com/powerpack/
[alfred]: https://www.alfredapp.com/
[cmux]: https://github.com/manaflow-ai/cmux
[direnv]: https://direnv.net/
[dracula]: https://draculatheme.com/
[hammerspoon]: http://www.hammerspoon.org/
[homebrew]: http://brew.sh/
[homesick]: https://github.com/technicalpickles/homesick
[pip]: https://pip.pypa.io/en/latest/
[starship]: https://starship.rs/
[uv]: https://github.com/astral-sh/uv
