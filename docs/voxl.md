# voxl

[voxl](https://github.com/tembo/voxl) streams a desktop to a web browser with
low latency. It sends the screen as H.264 over a WebSocket to a small web client
that decodes with WebCodecs. The viewer needs only a browser. It also carries
input, clipboard, audio, microphone, and file transfer. On a Mac it streams the
Mac's own screen through ScreenCaptureKit.

All three Macs have version 0.4.0. There is no Homebrew formula, so it builds
from source with cargo. The crate is `voxl-server` and the binary is `voxl`.

| Mac | Rust | Where `voxl` is |
| --- | ---- | --------------- |
| mac-mini-pro-2023 | mise 1.92.0 | `~/.local/share/mise/installs/rust/1.92.0/bin/` |
| mac-studio-2023 | mise 1.94.0 | `~/.local/share/mise/installs/rust/1.94.0/bin/` |
| mba-2025 | rustup (Homebrew `rust` is also installed) | `~/.cargo/bin/` |

!!! note

    With mise's Rust, `cargo install` puts `voxl` in that Rust version's own
    `bin/` folder. After mise installs a newer Rust, run
    `cargo install voxl-server` again. That folder is on the PATH only in a
    login shell, so start voxl with `bash -lc`. Over plain `ssh` even
    `bash -lc 'voxl ...'` may not find it, so start it with `hc run` instead
    (see [Start voxl](#start-voxl)).

## Install

Rust comes from mise. voxl also needs x264, Opus, pkgconf, and esbuild from
Homebrew.

```shell
brew install x264 opus pkgconf esbuild
cargo install voxl-server
voxl --version
```

The crates.io build links a stock x264. The repo's `nix-shell` build adds the
patches in `patches/x264`, which make small updates encode faster. The stream is
the same either way.

## Permissions

voxl needs **Screen Recording** to stream and **Accessibility** to take input.
Without Screen Recording it exits with `video init failed: display 1 is not
available for capture`. A sleeping display gives the same error, so wake it
first with `caffeinate -u -t 3`. Without Accessibility it streams but ignores the
viewer's mouse and keys.

macOS checks the app that starts voxl, not voxl itself, so the grant depends
on how voxl is started:

| Started from | App to grant |
| ------------ | ------------ |
| a Herdr window | Herdr (`/Applications/Herdr.app`) |
| `hc run`, including `--on` from another Mac | Herdr Core (`~/.local/share/herdr-core/active/Herdr Core.app`) |
| Terminal or Ghostty | that terminal app |

Grant both in **System Settings → Privacy & Security**, the same way as for
[agent-desktop](agent-desktop.md). Each Mac needs its own grants, and a person
has to be at the Mac to add them. To open the two panes from a shell:

```shell
open "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture"
open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
```

| Mac | Granted |
| --- | ------- |
| mac-mini-pro-2023 | Herdr: Screen Recording and Accessibility. Herdr Core: Screen Recording, so `hc run` works |
| mac-studio-2023 | Herdr Core: Screen Recording, so `hc run` works |
| mba-2025 | Herdr Core: Screen Recording, so `hc run` works |

## Password

Each Mac keeps its voxl password in `~/.config/voxl/password`. The start
command below reads it into `VOXL_PASSWORD`.

## HTTPS certificates

Each Mac serves voxl over HTTPS on its tailnet name with a Tailscale
certificate, so browsers and `httpx` trust it without warnings. The
certificate and key go in `~/.config/voxl/`, named after the host:

```shell
cd ~/.config/voxl
H=mac-studio-2023.tail7129b.ts.net
tailscale cert --cert-file "$H.crt" --key-file "$H.key" "$H"
```

The Studio has no `tailscale` command on the PATH (it uses the Tailscale app),
so run `/Applications/Tailscale.app/Contents/MacOS/Tailscale cert ...` there.

Tailscale certificates expire after 90 days. Run `tailscale cert` again and
restart voxl to renew one.

## Start voxl

Start voxl with `hc run`, so it keeps running after you leave. This needs the
Herdr Core grant on that Mac. The command reads the password file, finds the
Mac's certificate in `~/.config/voxl/`, and serves on the Mac's Tailscale
address:

```shell
hc run --on mac-mini-pro-2023 --name voxl --bg --no-parent --outlive-parent -- \
  bash -lc 'export PATH=$HOME/.cargo/bin:/opt/homebrew/bin:$PATH
    C=$HOME/.config/voxl; H=$(ls $C/*.crt | head -1); H=$(basename "$H" .crt)
    export VOXL_PASSWORD=$(cat $C/password)
    exec voxl --addr=$(tailscale ip -4) --port=6901 \
      --tls-cert=$C/$H.crt --tls-key=$C/$H.key --allowed-hosts=$H,${H%%.*}'
hc read mac-mini-pro-2023/<t>     # the log and any errors
hc kill mac-mini-pro-2023/<t>     # stop it
```

Use the same command with `--on mba-2025`. On the Studio, leave out `--on`
and replace `$(tailscale ip -4)` with `100.112.23.33`, because the Studio has
no `tailscale` command.

### As a LaunchAgent

`com.jefftriplett.voxl` starts voxl at login and starts it again when it
exits, for example after the display sleeps. It runs `~/bin/voxl-serve`, which
finds voxl, the certificate, the password file, and the Tailscale address on
each Mac. The log is `~/.local/log/voxl.log`.

```shell
just voxl service-install   # copy the plist and load it
just voxl status            # state and the end of the log
just voxl restart
just voxl stop              # until the next login
just voxl wake              # wake the display, so voxl can capture it
```

Under launchd, macOS checks the `voxl` binary itself, not Herdr Core, so grant
that binary Screen Recording and Accessibility on each Mac. A new build from
`cargo install` needs the grants again. The agent is installed on all three
Macs but stopped until those grants are in, and voxl runs from `hc run` meanwhile.

Add `--read-only` to let someone watch without taking control.

| Mac | Address | voxl URL |
| --- | ------- | -------- |
| mac-mini-pro-2023 | `100.99.130.28` | `https://mac-mini-pro-2023.tail7129b.ts.net:6901/` |
| mac-studio-2023 | `100.112.23.33` | `https://mac-studio-2023.tail7129b.ts.net:6901/` |
| mba-2025 | `100.81.174.37` | `https://mba-2025.tail7129b.ts.net:6901/` |
| beelink-minis-2026 | `100.100.243.70` | `https://beelink-minis-2026.tail7129b.ts.net:6901/` |

voxl answers only for IP addresses, `localhost`, and the names in
`--allowed-hosts`. The start command allows the Mac's full tailnet name and its
short name. The certificate covers only the full `*.tail7129b.ts.net` name, so
use that name in browsers and scripts.

## Connect

Open `https://<host>.tail7129b.ts.net:6901/` in a browser on any Mac on the
tailnet, and sign in with any user name and the password. Or open
`https://<host>.tail7129b.ts.net:6901/?token=<password>` to skip the prompt.
Add `?stats` for an FPS
overlay.

Check a running voxl from another Mac:

```shell
curl -s -o /dev/null -w '%{http_code}\n' https://mac-mini-pro-2023.tail7129b.ts.net:6901/healthz   # 200, no password needed
curl -u ":$VOXL_PASSWORD" -o shot.png https://mac-mini-pro-2023.tail7129b.ts.net:6901/screenshot
```

A request without the password gets a 401.

From Python with httpx:

```python
import os
import httpx

base = "https://mac-studio-2023.tail7129b.ts.net:6901"
shot = httpx.get(f"{base}/screenshot", auth=("", os.environ["VOXL_PASSWORD"]))
```

## Login

voxl asks for the password before it shows the desktop or accepts input.

| Way in | How |
| ------ | --- |
| The link | `https://host:6901/?token=<password>` |
| The browser prompt | any user name and the password |
| Scripts | `curl -u ":$VOXL_PASSWORD"` or `Authorization: Bearer <password>` |

## Useful flags

| Flag | Default | |
| ---- | ------- | - |
| `--addr`, `--port` | `127.0.0.1` on a Mac, `6901` | listen address |
| `--tls-cert`, `--tls-key` | none | serve HTTPS with this certificate and key |
| `--allowed-hosts` | IP addresses and `localhost` | other host names to answer for |
| `--read-only` | `false` | viewers watch only: no input, clipboard writes, uploads, or resizing |
| `--display` | main display | which monitor to stream, by index or display ID |
| `--enable-clipboard` | `true` | `true`, `in`, `out`, or `false` |
| `--file-transfers` | `upload,download` | `upload`, `download`, both, or `none` |
| `--files-root` | `$HOME` | the only folder the Files panel can reach |
| `--max-kbps` | `30000` | adaptive bitrate ceiling |
| `--tls` | `false` | serve HTTPS with a self-signed certificate |

## For agents and scripts

voxl has HTTP endpoints for agents. Send the password with each request.

```shell
# the screen as a PNG
curl -u ":$VOXL_PASSWORD" -o shot.png https://mac-studio-2023.tail7129b.ts.net:6901/screenshot
# an MP4 of the next 10 seconds
curl -u ":$VOXL_PASSWORD" -o clip.mp4 "https://mac-studio-2023.tail7129b.ts.net:6901/record?seconds=10"
# return once the screen has been still for 300 ms
curl -u ":$VOXL_PASSWORD" https://mac-studio-2023.tail7129b.ts.net:6901/wait
```

To set `VOXL_PASSWORD` in a shell without typing it:

```shell
export VOXL_PASSWORD="$(cat ~/.config/voxl/password)"
```

A recording reuses the stream's H.264, so it costs no extra CPU. It does not
include the cursor.

voxl shows the screen and agent-desktop operates it, so the two work together:
act with agent-desktop, then call `/wait` and `/screenshot` to see the result.

## Display sleep

voxl cannot capture a sleeping display. It wakes the display when it starts,
when a viewer connects, and on viewer input. A locked screen stays locked. If
the display falls asleep while voxl runs, voxl exits. Run it under launchd with
`KeepAlive` to start it again.

## Upgrading

```shell
cargo install voxl-server
```

`cargo install` replaces the binary when a newer version is published.
Restart voxl afterward.

Repeat on each Mac, or run remotely from another Mac:

```shell
hc run --on mac-mini-pro-2023 -- bash -lc 'cargo install voxl-server'
hc run --on mba-2025 -- bash -lc 'cargo install voxl-server'
```

## The Beelink (Linux)

On Linux voxl streams only X11 displays, and the Beelink's Omarchy desktop is
Wayland (Hyprland). So the Beelink serves a separate virtual desktop: Xvfb on
`:1` at 1920x1080, with Openbox and an xterm. The Hyprland screen is not
streamed.

voxl is built with cargo from mise's Rust (`~/.cargo/bin/voxl`), after
`pacman -S pkgconf clang x264 libyuv opus libpulse esbuild xorg-server-xvfb openbox xterm`.
`~/.local/bin/voxl-desktop` starts Xvfb, Openbox, and the xterm, then voxl with
the same password file and a Tailscale certificate in `~/.config/voxl/`. Start
it from any Mac:

```shell
hc run --on beelink-minis-2026 --name voxl --bg --no-parent --outlive-parent -- \
  bash -lc '~/.local/bin/voxl-desktop'
```
