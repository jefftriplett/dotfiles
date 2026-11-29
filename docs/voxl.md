# voxl

[voxl](https://github.com/tembo/voxl) streams a desktop to a web browser with
low latency. It sends the screen as H.264 over a WebSocket to a small web client
that decodes with WebCodecs. The viewer needs only a browser. It also carries
input, clipboard, audio, microphone, and file transfer. On a Mac it streams the
Mac's own screen through ScreenCaptureKit.

The Mac Studio has version 0.4.0. It is not on the Mini or the Air. There is no
Homebrew formula, so it builds from source with cargo. The crate is
`voxl-server` and the binary is `voxl`.

!!! note

    With mise's Rust, `cargo install` puts `voxl` in that Rust version's own
    `bin/` folder, such as `~/.local/share/mise/installs/rust/1.94.0/bin/`.
    After mise installs a newer Rust, run `cargo install voxl-server` again.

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

macOS asks for **Screen Recording** and **Accessibility**, for voxl or for the
app that starts it. Grant both in **System Settings → Privacy & Security**, the
same way as for [agent-desktop](agent-desktop.md). Each Mac needs its own
grants.

## Run

```shell
voxl --port=6901
# prints: open http://localhost:6901/?token=... to sign in
```

Open the link it prints. Add `?stats` to the URL for an FPS overlay.
`voxl --help` lists every flag with its default.

On a Mac, voxl listens on `127.0.0.1` unless `--addr` says otherwise, because
the stream is the whole screen. To watch from another Mac, bind it to that
Mac's Tailscale address instead of `0.0.0.0`:

```shell
voxl --addr="$(tailscale ip -4)" --port=6901
```

voxl answers only for IP addresses and `localhost`. To reach it by a host name,
such as `mac-studio-2023.tail7129b.ts.net`, name it with `--allowed-hosts`.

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
