# herdr

[Herdr][herdr] runs coding agents in terminals that stay alive. We use two
Herdr apps, **Herdr desktop** on the Macs and **Herdr mobile** on the phone.
Both are built on **herdr-core**, a small server on each Mac, and its CLI is
**`hc`**.

The older `herdr` CLI is a separate product, Herdr TUI. It is no longer
installed: it left the Brewfiles in `5e66a2f`. See [Herdr TUI](#herdr-tui-old)
at the end of this page.

It replaces the [tmux](tmux.md) and [cmux](cmux.md) setups, which are
deprecated.

## The pieces

| Piece | What it is | On the Macs |
| ----- | ---------- | ----------- |
| Herdr desktop | the window: spaces, tabs, and panes | `/Applications/Herdr.app`, CLI `herdr-app` |
| herdr-core | the server that keeps the terminals alive | `~/.local/share/herdr-core/`, ships with the app |
| `hc` | the herdr-core CLI: start, read, wait on, and talk to terminals | `~/.local/bin/hc` |
| Herdr mobile | the phone app | iPhone, iPad, and Android |
| Herdr TUI | the old terminal app, CLI `herdr` | removed |

The app shows terminals and arranges them. The terminals themselves run in
herdr-core, so they keep running when the window closes. Herdr TUI has its own
server, and it does not share agents with herdr-core.

## hc vs. herdr

Use `hc` for terminals and machines, and `herdr-app` for the window. Commands
that start with `herdr` are for Herdr TUI and do not reach herdr-core.

| Task | Now | Herdr TUI (old) |
| ---- | --- | --------------- |
| Server state | `hc server status` | `herdr status` |
| List terminals | `hc ls` | `herdr session list` |
| Attach to a terminal | `hc attach <t>` | `herdr session attach <name>` |
| Add another Mac | `hc machine add <ssh-name>` | `herdr machine add <ssh-name> --label <key>` |
| List the Macs | `hc machine ls` | `herdr machine list` |
| Run a command on another Mac | `hc exec --on <machine> <cmd>` | `herdr --machine <key> <command>` |
| Update | `hc update` | `herdr update` |
| Spaces in the window | `herdr-app ls` | |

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
`IdentityAgent none` and the local `~/.ssh/id_ed25519` key. Otherwise the
1Password agent waits for an approval on the screen, and `hc` stalls.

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
`home/.config/herdr-app/`.

`~/.config/herdr-app` is a real directory that Herdr writes to, so homesick
does not link it. Link the three files by hand on a new machine, then pick
`my-layout` in the app:

```shell
src=~/.homesick/repos/dotfiles/home/.config/herdr-app
mkdir -p ~/.config/herdr-app/mods/my-status ~/.config/herdr-app/layouts
ln -sf $src/mods/my-status/main.js ~/.config/herdr-app/mods/my-status/main.js
ln -sf $src/mods/my-status/mod.json ~/.config/herdr-app/mods/my-status/mod.json
ln -sf $src/layouts/my-layout.json ~/.config/herdr-app/layouts/my-layout.json
herdr-app do layout.switch '{"name":"my-layout"}'
```

The Beelink has no clone of this repo, so its files are copies, not links:
`~/bin/herdr-model-label`, `~/.claude/statusline-command.sh` (with
`statusLine` in `~/.claude/settings.json`), `~/.codex/hooks.json` (with
`hooks = true` under `[features]`), and the `my-status` mod. It keeps its
`terminals-dracula` layout, with a 28px `status` block that shows
`my-status` added at the bottom. Copy the files again after changing them
here.

## Permissions

macOS checks Herdr (`/Applications/Herdr.app`) when a tool in a Herdr terminal
asks for Accessibility or Screen Recording, including over ssh. Grant Herdr in
**System Settings → Privacy & Security**, then restart Herdr. On the Mini, the
Accessibility grant for [agent-desktop](agent-desktop.md) applied only after a
restart.

## Moshi

[Moshi](moshi.md) works with herdr. `moshi-hook context` finds the herdr
session of the caller, so an agent in a herdr pane reports the correct
session to Moshi.

Moshi has a dedicated Herdr control mode (**Settings → Terminal → Herdr**,
requires herdr 0.9+) that shows only the selected pane, without herdr's own
sidebar and tabs. That mode was set up with Herdr TUI and has not been checked
against herdr-core.

## Herdr TUI (old)

Herdr TUI is the original Herdr, a terminal app with its own server and the
`herdr` CLI. It is no longer installed on the Macs. This section stays for
reference.

Its files are in `~/.config/herdr/`. The repo tracks only `config.toml`, which
homesick links:

```toml
onboarding = false

[theme]
name = "dracula"
auto_switch = false

[ui.toast]
delivery = "herdr"
```

After an edit, `herdr server reload-config` applied it to the running server.

Ghostty binds `cmd+c` to copy at all times, because herdr owns the mouse and the
default binding can send a bare `c` into the pane. See
`home/.config/ghostty/config`.

Its commands:

```shell
herdr                       # launch or attach to the persistent session
herdr status                # show the client and the server
herdr session list          # list the named sessions
herdr session attach <name> # attach to a named session
herdr server reload-config  # reload config.toml
herdr update                # install the latest version
herdr machine add mac-studio-2023 --label studio
herdr --remote mac-studio-2023 --session default
```

The installer is `curl -fsSL https://herdr.dev/install.sh | sh`.

[herdr]: https://herdr.dev
