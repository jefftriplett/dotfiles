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
| mac-mini-pro-2023 | mise | `~/.local/share/mise/installs/rust/1.92.0/bin/` |
| mac-studio-2023 | mise | `~/.local/share/mise/installs/rust/1.94.0/bin/` |
| mba-2025 | rustup (Homebrew `rust` is also installed) | `~/.cargo/bin/` |

!!! note

    With mise's Rust, `cargo install` puts `voxl` in that Rust version's own
    `bin/` folder. After mise installs a newer Rust, run
    `cargo install voxl-server` again. That folder is on the PATH only in a
    login shell, so over ssh use `bash -lc 'voxl ...'`.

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
Without Screen Recording it exits with `video init failed`. Without
Accessibility it streams but ignores the viewer's mouse and keys.

macOS checks the app that starts voxl, not voxl itself, so the grant depends
on how voxl is started:

| Started from | App to grant |
| ------------ | ------------ |
| a Herdr window | Herdr (`/Applications/Herdr.app`) |
| `hc run`, including `--on` from another Mac | Herdr Core (`~/.local/share/herdr-core/active/Herdr Core.app`) |
| Terminal or Ghostty | that terminal app |

Grant both in **System Settings → Privacy & Security**, the same way as for
[agent-desktop](agent-desktop.md). Each Mac needs its own grants, and a person
has to be at the Mac to add them.

| Mac | Granted |
| --- | ------- |
| mac-mini-pro-2023 | Herdr: Screen Recording and Accessibility |
| mac-studio-2023 | not yet |
| mba-2025 | Herdr Core: Screen Recording (Accessibility not tested) |

## Serve a Mac's screen

Serve on the Mac's Tailscale address, so only the tailnet can reach it. On a
Mac voxl listens on `127.0.0.1` by default, and `0.0.0.0` would expose the whole
screen and `$HOME` to the local network.

Set the password with `VOXL_PASSWORD`, so the same one works for the browser
and for scripts:

```shell
export VOXL_PASSWORD="$(openssl rand -hex 16)"
voxl --addr="$(tailscale ip -4)" --port=6901
```

To start it on another Mac and keep it running after you leave, use `hc`. It
then needs the Herdr Core grant on that Mac.

```shell
hc run --on mac-studio-2023 --name voxl --bg --no-parent --outlive-parent -- \
  bash -lc 'exec voxl --addr=100.112.23.33 --port=6901'
hc read mac-studio-2023/<t>     # the sign-in link and any errors
hc kill mac-studio-2023/<t>     # stop it
```

Without `VOXL_PASSWORD`, voxl makes up a password at each start and prints a
sign-in link with it. Read the link with `hc read`.

Add `--read-only` to let someone watch without taking control.

The Studio has no `tailscale` command (it uses the Tailscale app), so pass its
address from this table instead of `$(tailscale ip -4)`:

| Mac | Address | voxl URL |
| --- | ------- | -------- |
| mac-mini-pro-2023 | `100.99.130.28` | `http://100.99.130.28:6901/` |
| mac-studio-2023 | `100.112.23.33` | `http://100.112.23.33:6901/` |
| mba-2025 | `100.81.174.37` | `http://100.81.174.37:6901/` |

## Connect

Open the sign-in link that voxl prints, `http://<address>:6901/?token=<password>`,
in a browser on any Mac on the tailnet. Or open `http://<address>:6901/` and
sign in with any user name and the password. Add `?stats` for an FPS overlay.

voxl answers only for IP addresses and `localhost`. A host name such as
`http://mac-studio-2023:6901/` gets a 403 until voxl is started with that
name:

```shell
voxl --addr=100.112.23.33 --port=6901 \
  --allowed-hosts=mac-studio-2023,mac-studio-2023.tail7129b.ts.net
```

Check a running voxl from another Mac:

```shell
curl -s -o /dev/null -w '%{http_code}\n' http://100.99.130.28:6901/healthz   # 200, no password needed
curl -u ":$VOXL_PASSWORD" -o shot.png http://100.99.130.28:6901/screenshot
```

A request without the password gets a 401.

## Login

voxl asks for a password before it shows the desktop or accepts input. Set one
with `VOXL_PASSWORD` or `--basic-auth-password`. Otherwise voxl makes one up at
start and prints a link that signs you in.

| Way in | How |
| ------ | --- |
| The printed link | `http://host:6901/?token=<password>` |
| The browser prompt | any user name and the password |
| Scripts | `curl -u ":$VOXL_PASSWORD"` or `Authorization: Bearer <password>` |

## Useful flags

| Flag | Default | |
| ---- | ------- | - |
| `--addr`, `--port` | `127.0.0.1` on a Mac, `6901` | listen address |
| `--read-only` | `false` | viewers watch only: no input, clipboard writes, uploads, or resizing |
| `--display` | main display | which monitor to stream, by index or display ID |
| `--enable-clipboard` | `true` | `true`, `in`, `out`, or `false` |
| `--file-transfers` | `upload,download` | `upload`, `download`, both, or `none` |
| `--files-root` | `$HOME` | the only folder the Files panel can reach |
| `--max-kbps` | `30000` | adaptive bitrate ceiling |
| `--tls` | `false` | serve HTTPS with a self-signed certificate |

## For agents and scripts

voxl has HTTP endpoints for agents. Start it with `VOXL_PASSWORD` set and send
the password with each request.

```shell
# the screen as a PNG
curl -u ":$VOXL_PASSWORD" -o shot.png localhost:6901/screenshot
# an MP4 of the next 10 seconds
curl -u ":$VOXL_PASSWORD" -o clip.mp4 "localhost:6901/record?seconds=10"
# return once the screen has been still for 300 ms
curl -u ":$VOXL_PASSWORD" localhost:6901/wait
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

Repeat on each Mac, or run remotely from another Mac:

```shell
ssh mac-studio-2023 "bash -lc 'cargo install voxl-server'"
ssh mac-mini-pro-2023 "bash -lc 'cargo install voxl-server'"
ssh mba-2025 "bash -lc 'cargo install voxl-server'"
```
