# wayvnc

[wayvnc](https://github.com/any1/wayvnc) is a VNC server for wlroots-based
Wayland compositors like Hyprland. The Beelink (`beelink-minis-2026`) uses it to
share its real Omarchy desktop, because voxl streams only X11 on Linux.

## Connect

From a Mac on the tailnet, open TigerVNC Viewer (`brew install --cask tigervnc`)
and connect to:

```
beelink-minis-2026.tail7129b.ts.net:5900
```

Sign in as `jefftriplett` with the shared voxl password (the one in
`~/.config/voxl/password` on the Macs). Or from a shell:

```shell
/Applications/TigerVNC.app/Contents/MacOS/TigerVNC\ Viewer beelink-minis-2026.tail7129b.ts.net:5900
```

macOS Screen Sharing can't connect: wayvnc offers only encrypted logins
(VeNCrypt with TLS, and RSA-AES), and Screen Sharing speaks neither.

## In a browser

The Vivaldi bookmark "beelink-minis-2026 vnc" (Home folder, default profile)
opens the desktop in a tab with noVNC:

```
https://beelink-minis-2026.tail7129b.ts.net:6080/vnc.html?autoconnect=true&resize=scale&path=websockify%3Ftoken%3D<password>
```

The token is the shared voxl password, URL-encoded. websockify serves noVNC
over HTTPS with the Tailscale certificate and connects only requests with that
token, to a second wayvnc (`wayvnc-web`) that listens on `127.0.0.1:5901` with
no login of its own. Only the Beelink itself can reach that port.

noVNC can't log in to the TigerVNC wayvnc on port 5900. It doesn't speak
wayvnc's RSA-AES, wayvnc offers plain VeNCrypt only without TLS, and choosing
Apple's ARD login crashes wayvnc 0.10.2.

| Service | What | Listens on |
| ------- | ---- | ---------- |
| `wayvnc` | TigerVNC, TLS login | tailnet `:5900` |
| `wayvnc-web` | for noVNC, no login | `127.0.0.1:5901` |
| `novnc` | websockify, noVNC files, token check | tailnet `:6080`, HTTPS |

noVNC is the GitHub release in `~/.local/share/novnc`, and websockify comes
from `uv tool install websockify`. The token is in
`~/.config/wayvnc/novnc-tokens` as `<password>: 127.0.0.1:5901`.

## Setup on the Beelink

```shell
sudo pacman -S wayvnc
```

`~/.config/wayvnc/config` listens only on the Beelink's Tailscale address,
port 5900, and requires a username and password over TLS with the Tailscale
certificate:

```ini
address=<tailscale ip -4>
port=5900
enable_auth=true
username=jefftriplett
password=<password>
certificate_file=/home/jefftriplett/.config/wayvnc/beelink-minis-2026.tail7129b.ts.net.crt
private_key_file=/home/jefftriplett/.config/wayvnc/beelink-minis-2026.tail7129b.ts.net.key
rsa_private_key_file=/home/jefftriplett/.config/wayvnc/rsa_key.pem
```

The certificate comes from `sudo tailscale cert` and expires after 90 days, on
2027-03-17 for the current one. Get a new one and restart wayvnc to renew it.

The systemd user service `~/.config/systemd/user/wayvnc.service` starts wayvnc
with the Hyprland session (`graphical-session.target`) and restarts it if it
fails:

```shell
systemctl --user status wayvnc
systemctl --user restart wayvnc
journalctl --user -u wayvnc -b
```

wayvnc shares one monitor. It shows the lock screen when the session is locked.
