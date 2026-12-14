# Rex

[Rex][rex] is a terminal multiplexer with a Mac app. Each Mac runs its own
**Rex server**, which keeps the sessions alive, and the **Rex app**, which
shows them. The `rex` CLI talks to the server: it opens sessions, tabs
("windows") and panes ("blocks"), runs commands, reads terminal output and
controls the app. Rex is in beta; all three Macs run app `0.1.0-preview.37`.

Rex's configuration file is `init.lua`, but none of the setup below lives in
it. The theme, font and remote hosts are app settings, kept per Mac in the
`com.superlogical.rex` preferences, so each Mac is set up by hand.

## The CLI

`rex` comes with the Rex server, inside the app's support folder. It is not
in Homebrew:

```text
~/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex
```

ssh sessions don't have that folder on their `PATH`, and Rex looks for `rex`
in `~/.local/bin` when it connects over ssh. On the studio,
`~/.local/bin/rex` is a symlink to the path above.

`rex __internal skill` prints the guide for agents (also
`rex skill show`), and the docs are at
<https://www.superlogical.com/rex/docs>. Add `.md` to any docs address to
get the page as Markdown, and `llms.txt` lists every page.

## Machine to machine

Every Rex server serves itself over Tailscale, using the Tailscale built into
Rex: **Settings > Server > Tailscale > Serve over Tailscale**. The Mac does
not need its own Tailscale for this. The first time, the server signs in to
Tailscale and then waits a few seconds for its HTTPS certificate;
`rex server status` shows `https: pending` until the certificate is ready.

| Mac | Rex host label | Address |
| --- | -------------- | ------- |
| mini | `mini` | `https://mac-mini-pro-2023-rex.tail7129b.ts.net` |
| studio | `studio` | `https://rex-studio.tail7129b.ts.net` |
| air | `mba` | `https://macbook-air-2025-rex.tail7129b.ts.net` |

The air's Rex label is `mba`, not `air` as in the [Machine List](machines.md).

Each Mac is its own Rex "home", so each one keeps its own list of hosts. Every
Mac lists the other two. There are two lists to keep up:

- **`rex hosts`**, the CLI's list. It is what `rex -S <label>` uses.
- **Settings > Remote Hosts** in the app. It decides which hosts' sessions the
  app shows. The app has an **Add Remote Host…** command, but it opens a
  dialog, so the CLI can't fill it in. Add each host there by hand.

```shell
rex hosts add studio https://rex-studio.tail7129b.ts.net
rex hosts check                 # every host and whether it answers
rex -S studio session ls        # run any command on another Mac
rex -S studio client ls         # which apps are connected to that Mac
```

`rex -S <label> client ls` is the way to check the app's list from the
outside. Each Mac's server should show the other two apps, connected
`over tailscale`.

### ssh addresses

Rex can also reach a server over ssh (`ssh://mac-studio-2023`), and its docs
recommend that. The `rex` CLI on the mini is too old for it: it reports
`unsupported server endpoint scheme "ssh"`. The Tailscale addresses avoid the
problem.

## Theme and font

Rex imports Ghostty theme files directly, so it uses the same Dracula
palette file as [Ghostty](index.md#theme). On each Mac:

```shell
c=$(rex client ls | awk '/ app /{print $NF; exit}')    # this Mac's app
rex -C "$c" do client.theme.import path=/Applications/Ghostty.app/Contents/Resources/ghostty/themes/Dracula
rex -C "$c" do client.setting.themes.dark.palette value=Dracula
rex -C "$c" do client.setting.terminal.typography.font value="Hack Nerd Font Mono"
rex -C "$c" do client.setting.terminal.typography.size value=20
rex -C "$c" do client.setting.terminal.advanced_fonts.ligatures value=false
```

Client IDs change every time the app reconnects, so look one up first. The
import saves a custom theme named "Dracula". Only the dark theme is set; light
mode still uses Rex's `merino-light`.

The font size follows each Mac's Ghostty font size:

| Mac | Font size |
| --- | --------- |
| mini | 20 |
| studio | 26 |
| air | 28 |

The studio and the air used to use Ghostty's **Dracula+** theme, which has a
darker `#212121` background. It is still installed on both as a custom theme.

To see what a Mac has saved:

```shell
defaults read com.superlogical.rex | grep -E 'darkThemeID|terminalFont|Ligatures'
```

## Troubleshooting

- **`rex -S air` (or any wrong label) runs on this Mac.** If no host matches
  the label or its address doesn't answer, Rex falls back to the local server
  without an error. Run `rex hosts check` first.
- **A host shows as unreachable.** Make sure that Mac is awake and on
  Tailscale. The air drops off when it sleeps.
- **`ssh mba-2025` times out but the air is online.** `~/.ssh/config` lists
  several addresses for that name and tries them in order, and the first can
  fail. `ssh 100.81.174.37` (its Tailscale IP) works.
- **"Connect Host…" isn't available.** The app's connect and disconnect
  commands work only on hosts already in the app's own Remote Hosts list. A
  host added with `rex hosts add` alone isn't in that list.

[rex]: https://www.superlogical.com/rex

## rex-workspaces

[rex-workspaces](https://github.com/babarot/rex-workspaces) opens a Rex
session per Git repository and a tab per worktree. It is installed on the Mini
and the Studio with `brew install babarot/tap/rex-workspaces`, and set up in
`~/.config/rex/init.lua`, which is not in this repo yet.

- **⌘N** picks a repository from `~/Projects` and `~/Work` and opens its
  session.
- **⌃⌘N** makes a worktree of the focused pane's repository in a new tab.
- **Workspaces: Finish Worktree** in the command palette closes the tab and
  removes the worktree, if its work is all in Git elsewhere.

The Rex server starts with only `/usr/bin:/bin:/usr/sbin:/sbin` on its PATH,
so it cannot find `rex-workspaces` or `rex`. `init.lua` sets
`bin = "/Users/jefftriplett/bin/rex-workspaces-env"`, a wrapper that adds
Homebrew and `~/.local/bin` to the PATH.
