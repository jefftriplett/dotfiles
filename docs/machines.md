# Machine List

## Hardware

| Key | Machine | Chip | RAM | Role |
| --- | ------- | ---- | --- | ---- |
| `studio` | Mac Studio (2023) | M2 Max | 64 GB | Desktop, most long-running tmux sessions |
| `mini` | Mac Mini Pro (2023) | M2 Pro | 32 GB | Desktop, second set of sessions |
| `air` | MacBook Air (2025) | M4 | 32 GB | Laptop, portable dev |
| `beelink` | Beelink MINI S (`beelink-minis-2026`) | Intel N150 | 16 GB | Omarchy Linux; in `hc` and `projects machines`; on the tailnet at `beelink-minis-2026.tail7129b.ts.net` |

### Peripherals

| Device | Connected to |
| ------ | ------------ |
| Elgato Stream Deck (15-key) | mini, studio |
| Elgato Stream Deck Pedal (3-key) | studio |
| Elgato Key Light A160 | mini (USB), all (Control Center) |
| [GL.iNet GL-RM10](https://www.gl-inet.com/en-us/products/gl-rm10) remote KVM | mini, studio (one each) |
| [Blackmagic ATEM Mini Pro](https://www.blackmagicdesign.com/products/atemmini) live switcher | studio (USB; webcam + audio device) |
| CyberPower CP900AVR2 UPS | studio (USB) |

See [Stream Deck](stream-deck.md) for profile and button configuration, and
[UPS and Mac Studio Reboots](ups.md) for the UPS and the studio's unexpected restarts.

The KVM shows up on the Mac as a display named `GLKVM`. On the studio it is the
bottom-right display of the 2x2 grid — see [Hammerspoon](hammerspoon.md).

## Configuration

The Macs live in the `[machines]` table of the project registry, `~/Projects/projects.toml`
— see [Project Registry](projects.md). Every machine gets a short key you type
(`studio`) and an ssh name that has to resolve (`mac-studio-2023`):

```toml
[machines.studio]
host = "mac-studio-2023"

[machines.air]
host = "mba-2025"
hostname = "MacBook-Air-2025"   # only when it differs from the ssh name
```

`hostname` exists because the machine you are sitting at has to be recognized so it is
skipped rather than dialed. The Air answers to `mba-2025` over ssh but reports
`MacBook-Air-2025` as its own hostname, and without the mapping it would try to reach its
own address.

Names must be resolvable by ssh — Tailscale MagicDNS or a `Host` entry in `~/.ssh/config`.
The short key works anywhere a host does, so `tmux-remote-ls --host studio` and
`cmux-tmux-sync --host studio` both do what you would expect.

`projects machines` edits the table for you, keeping entries sorted:

```shell
projects machines                                     # list what is configured
projects machines add test --host mac-test-2026       # add a machine
projects machines add test --host mac-test-2026 --hostname Mac-Test-2026
projects machines add test --host mac-test-2026 --check   # only add if ssh answers
projects machines remove test                         # refuses while projects point at it
```

Hand-editing is still fine — the command uses a format-preserving TOML writer, so comments
and layout survive a round trip either way.

`$TMUX_REMOTE_HOSTS` (space separated) overrides the table for a single run, and `--host`
overrides both:

```shell
TMUX_REMOTE_HOSTS="mac-studio-2023" tmux-remote-ls
```

`tmux-remote-ls`, `cmux-tmux-sync`, and `cmux-doctor` all read the same table. With nothing
configured and no `--host`, they report what to fix rather than falling back to a built-in
list.

## Migrating from `hosts.toml`

The list used to live in `~/.config/cmux-tmux/hosts.toml` as a flat `hosts = [...]` array
with a separate `[aliases]` table. `projects init` imports it:

```shell
projects init          # reads hosts.toml, writes ~/Projects/projects.toml
projects machines      # rename the keys by hand if you want shorter ones
projects import -n     # then import the projects themselves
```

`hosts.toml` is still read on any machine whose registry has no `[machines]` table, so the
two can coexist while the dotfiles roll out. There is no longer a command to edit `hosts.toml`
— `projects machines` is the one way in, and the fallback exists only so a machine that has
not been migrated yet keeps working.
