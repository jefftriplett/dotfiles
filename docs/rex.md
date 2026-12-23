# Rex

[Rex][rex] is a terminal multiplexer with a Mac app. Each Mac runs its own
**Rex server**, which keeps the sessions alive, and the **Rex app**, which
shows them. The `rex` CLI talks to the server: it opens sessions, tabs
("windows") and panes ("blocks"), runs commands, reads terminal output and
controls the app. All three Macs run Rex `1.0.1`.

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

The three Macs serve over Tailscale. The Beelink is a Linux box with no app;
its Rex server is reached over ssh, and Rex starts `~/.local/bin/rex` there.

| Machine | Rex host label | Address |
| ------- | -------------- | ------- |
| mini | `mini` | `https://mac-mini-pro-2023-rex.tail7129b.ts.net` |
| studio | `studio` | `https://mac-studio-2023-rex.tail7129b.ts.net` |
| air | `air` | `https://macbook-air-2025-rex.tail7129b.ts.net` |
| beelink | `beelink-minis-2026` | `ssh://jefftriplett@beelink-minis-2026.tail7129b.ts.net` |

The `-rex` names are Rex's own Tailscale devices, separate from the Macs'
devices. They answer only HTTPS, not ssh, so never use `ssh://` with a `-rex`
name. The Studio's used to be `rex-studio`; that name no longer exists.

Each Mac is its own Rex "home", so each one keeps its own list of hosts. Every
Mac lists the other two Macs and the Beelink, and the Beelink lists the three
Macs (its CLI is `~/.local/bin/rex`). There are two lists to keep up,
and they are separate:

- **`rex hosts`**, the CLI's list. It is what `rex -S <label>` uses.
- **The app's server list** (**Settings > Remote Hosts**). It decides which
  hosts' sessions the app shows, and the CLI does not change it. The app has
  an **Add Remote Host…** command, but it opens a dialog, so the CLI can't
  fill it in. Add or edit each host there by hand.

```shell
rex hosts add studio https://mac-studio-2023-rex.tail7129b.ts.net
rex hosts edit studio --endpoint https://mac-studio-2023-rex.tail7129b.ts.net
rex hosts remove mba
rex hosts check                 # every host and whether it answers
rex -S studio session ls        # run any command on another Mac
rex -S studio client ls         # which apps are connected to that Mac
```

`rex -S <label> client ls` is the way to check the app's list from the
outside. Each Mac's server should show all three apps: its own `over unix`,
the other two `over tailscale`. The Beelink shows all three `over unix`,
because they come in through ssh.

To see the app's list on a Mac, decode `RexSync.servers` (JSON stored as
data):

```shell
python3 -c 'import plistlib,json,os
d = plistlib.load(open(os.path.expanduser("~/Library/Preferences/com.superlogical.rex.plist"), "rb"))
for r in json.loads(d["RexSync.servers"])["records"]: print(r["name"], r["locators"])'
```

The app logs each failed connection with the address it tried:

```shell
log show --last 10m --predicate 'process == "Rex" AND eventMessage CONTAINS "connectionFailed"' --style compact
```

### ssh addresses

An `ssh://` address needs the machine's real ssh name and a host key that
`~/.ssh/known_hosts` knows **under that exact name**. A key saved only under
the short name (`beelink-minis-2026`) does not count for the full tailnet
name, and Rex reports `Host key verification failed`. Check that the key is
the same as the one already saved, then add it under the full name:

```shell
ssh-keyscan -t ed25519 beelink-minis-2026.tail7129b.ts.net | ssh-keygen -lf -
ssh-keygen -F beelink-minis-2026 -l      # the fingerprints must match
ssh-keyscan -t ed25519 beelink-minis-2026.tail7129b.ts.net >> ~/.ssh/known_hosts
```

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
