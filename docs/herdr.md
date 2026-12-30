# herdr

[Herdr][herdr] runs coding agents in terminals that stay alive. We use two
Herdr apps, **Herdr desktop** on the Macs and **Herdr mobile** on the phone.
Both are built on **herdr-core**, a small server on each Mac, and its CLI is
**`hc`**.

The older `herdr` CLI, Herdr TUI, is not installed. Use `hc` and `herdr-app`.

It replaces the [tmux](tmux.md) and [cmux](cmux.md) setups, which are
deprecated.

## The pieces

| Piece | What it is | On the Macs |
| ----- | ---------- | ----------- |
| Herdr desktop | the window: spaces, tabs, and panes | `/Applications/Herdr.app`, CLI `herdr-app` |
| herdr-core | the server that keeps the terminals alive | `~/.local/share/herdr-core/`, ships with the app |
| `hc` | the herdr-core CLI: start, read, wait on, and talk to terminals | `~/.local/bin/hc` |
| Herdr mobile | the phone app | iPhone, iPad, and Android |

The app shows terminals and arranges them. The terminals themselves run in
herdr-core, so they keep running when the window closes.

## hc and herdr-app

Use `hc` for terminals and machines, and `herdr-app` for the window.

| Task | Command |
| ---- | ------- |
| Server state | `hc server status` |
| List terminals | `hc ls` |
| Attach to a terminal | `hc attach <t>` |
| Add another Mac | `hc machine add <ssh-name>` |
| List the Macs | `hc machine ls` |
| Run a command on another Mac | `hc exec --on <machine> <cmd>` |
| Update | `hc update` |
| Spaces in the window | `herdr-app ls` |

`hc --help` lists every command, and `herdr-app --skill` explains how an agent
drives the window and where `hc` fits.

## Machine to machine

herdr-core connects the Macs over ssh. Each Mac runs its own herdr-core. The ssh
names are the same names as in the [Machine List](machines.md), and they resolve
through Tailscale MagicDNS or `~/.ssh/config`.

```shell
hc machine add mac-studio-2023
hc machine add mba-2025
hc machine add beelink-minis-2026
hc machine ls
```

`hc machine add` checks the remote `hc` and saves the machine. Each Mac has the
other two Macs and the Beelink (`beelink-minis-2026`, Omarchy Linux). The
Beelink has its own `hc` in `~/.local/bin` and lingering turned on, so its
terminals keep running after you log out.

The Beelink has the three Macs too. It signs in with its own
`~/.ssh/id_ed25519` key, which is in each Mac's `~/.ssh/authorized_keys`. Its
`~/.ssh/config` sets the user per Mac, because the Studio's account name is
`jeffreytriplett` and the others are `jefftriplett`.

Each machine needs a `Host` entry in `~/.ssh/config`, before `Host *`, with
`IdentityAgent none` and the local key (see [SSH keys](ssh-keys.md)). Otherwise
the 1Password agent waits for an approval on the screen, and `hc` stalls.

To work on another Mac:

```shell
hc exec --on mac-studio-2023 hostname     # run one command there
hc run --on mac-studio-2023 <cmd>         # start a terminal there
hc file read --on mac-studio-2023 <path>  # read a file there
hc machine update mac-studio-2023         # copy this hc there and restart it
```

In the desktop app, a new space can open on another Mac:
`herdr-app do space.new --name "<name>" --machine <machine> --folder <path>`.

## Herdr mobile

Herdr mobile is free, from the App Store and Google Play. The phone connects to
herdr-core on each Mac over SSH, with no Herdr account and no server in between.
Away from home, Tailscale gets it there, and Tailscale SSH works without a key.
It offers machines from your Tailscale devices and your SSH config.

Herdr mobile works only with herdr-core. It does not support Herdr TUI.

## Model in the app footer

The Herdr desktop app footer shows the model of the focused agent.
`~/bin/herdr-model-label` stores it as a `model` label on the agent's
terminal (`hc label`), and a clone of the footer mod reads that label.

- **Claude Code** runs the script from its status line command
  (`~/.claude/statusline-command.sh`), so `/model` switches are followed.
- **Codex** runs it from the `SessionStart`, `UserPromptSubmit` and `Stop`
  hooks in `~/.codex/hooks.json`. It reads the model from the session file,
  and falls back to `model` in `~/.codex/config.toml` before the first turn.

The footer is the `my-status` mod, used by the `my-layout` layout. These
are clones of the shipped `workspace-status` mod and `main` layout, because
Herdr replaces edited shipped files. Both live in this repo under
`herdr-app/`.

## Sorting the spaces

The Spaces list in the sidebar is the `my-spaces` mod, a clone of the shipped
`spaces` mod. Each machine heading has a sort control next to its `+`. A click
moves to the next sort order. A right-click on the heading opens a menu, where
you pick the order (a check mark shows the current one):

| Control | Order |
| ------- | ----- |
| `⇅` | manual: drag a space to move it (the shipped behavior) |
| `A–Z` | name, with no difference between upper and lower case, and `api2` before `api10` |
| `Recent` | the space with the most recent change of agent state first |
| `Status` | blocked, then done, working, and idle |

A worktree space stays under its main checkout and moves with it. The sort
order applies only to this screen. The stored order of the spaces does not
change, so `⇅` gives back the drag order, and `ctrl-1` to `ctrl-9` still use
the stored order. Drag is off while a heading is sorted.

A right-click on a space opens its menu, with **Star** at the top, then the
usual items (Rename, the worktree items, Close). A star marks the repo of the
space, so every space of that repo, on every machine, gets a ★. A space that is
not in a git repo gets the star for itself. Starred spaces go first under their
heading in every sort order, and each group keeps the selected order. In the
manual order, a drag moves a space only among the starred spaces or only among
the other spaces.

The machine headings are in A–Z order under "This computer", which is always
first. To change the order, right-click a machine heading and pick **Move up**
or **Move down**. **Reset machines to A–Z** removes the custom order. A
machine that is not in the custom order goes at the end, in A–Z order.

Each Mac keeps its own sort order for each heading, its own order of the
machines, and its own stars. The orders are in
`shared("my-spaces.sort")`, `shared("my-spaces.machine-order")` and
`shared("my-spaces.favorites")`, which Herdr saves in
`~/.config/herdr-app/shared.json`, so they stay after a restart of the app or
the Mac.

## Linking the mods

`~/.config/herdr-app` is a real directory that Herdr writes to. The files
for it live in `herdr-app/` at the top of the repo, outside `home/`, so
homesick never links them. If the folder were under `home/.config/`, homesick
would link the whole of `~/.config/herdr-app` into the repo, and Herdr would
then write its own files into the repo. Link the six files by hand on a new
machine, then pick `my-layout` in the app:

```shell
src=~/.homesick/repos/dotfiles/herdr-app
mkdir -p ~/.config/herdr-app/mods/my-status ~/.config/herdr-app/mods/my-spaces ~/.config/herdr-app/layouts ~/.config/herdr-app/themes
ln -sf $src/mods/my-status/main.js ~/.config/herdr-app/mods/my-status/main.js
ln -sf $src/mods/my-status/mod.json ~/.config/herdr-app/mods/my-status/mod.json
ln -sf $src/mods/my-spaces/main.js ~/.config/herdr-app/mods/my-spaces/main.js
ln -sf $src/mods/my-spaces/mod.json ~/.config/herdr-app/mods/my-spaces/mod.json
ln -sf $src/layouts/my-layout.json ~/.config/herdr-app/layouts/my-layout.json
ln -sf $src/themes/dracula.json ~/.config/herdr-app/themes/dracula.json
herdr-app do layout.switch '{"name":"my-layout"}'
```

Herdr reloads a mod when a file in its folder changes, but it looks at the
link, not at the repo file. After an edit or a `git pull`, touch the link so
Herdr loads the new code:

```shell
touch -h ~/.config/herdr-app/mods/my-spaces/main.js
```

The Beelink has no clone of this repo, so its files are copies, not links:
`~/bin/herdr-model-label`, `~/.claude/statusline-command.sh` (with
`statusLine` in `~/.claude/settings.json`), `~/.codex/hooks.json` (with
`hooks = true` under `[features]`), and the `my-status` mod. It keeps its
`terminals-dracula` layout, with a 28px `status` block that shows
`my-status` added at the bottom. Copy the files again after changing them
here.

The Beelink also has a copy of the `my-spaces` mod. Its `terminals-dracula`
layout has a 240px `sidebar` block with `my-spaces` at the left, and the tab
bar, the panes and `my-status` are in a `work` column at the right. The
layout from before the sidebar is in `terminals-dracula.json.bak-2026-12-29`.

## Permissions

macOS checks Herdr (`/Applications/Herdr.app`) when a tool in a Herdr terminal
asks for Accessibility or Screen Recording, including over ssh. Grant Herdr in
**System Settings → Privacy & Security**, then restart Herdr. On the Mini, the
Accessibility grant for [agent-desktop](agent-desktop.md) applied only after a
restart.

## Moshi

[Moshi](moshi.md) reaches herdr-core only through moshi-hook. herdr-core's own
`hc attach` shows one terminal, so Moshi cannot attach to it directly. On each
Mac, `moshi-hook context` in a Herdr terminal reports `"kind": "hc"`, and
`moshi-hook doctor` lists `hc` under Multiplexers.

In Moshi, the session picker lists the Herdr spaces. While the Herdr window is
open, the Moshi view follows the terminal selected in the window. While the
window is closed, it follows the terminal selected in Moshi's sidebar.

| Feature | moshi-hook | Moshi on iOS |
| ------- | ---------- | ------------ |
| Spaces and the terminal view | 0.4.45 | 4.2.5 |
| Spaces while the Herdr window is closed | 0.4.46 | 4.2.5 |
| Named cores | 0.4.47 | 4.3.0 |
| New worktree from a space | 0.4.60 | current |

The three Macs run moshi-hook 0.4.93. Source:
[Moshi: Herdr Core](https://getmoshi.app/docs/herdr-core).

The **Settings → Terminal → Herdr** control mode in Moshi is for Herdr TUI. It
runs the `herdr` CLI over SSH, and `herdr` is not installed, so the mode does
nothing here.

[herdr]: https://herdr.dev
