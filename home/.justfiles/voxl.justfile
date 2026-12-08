# ----------------------------------------------------------------
# voxl recipes
# ----------------------------------------------------------------

set dotenv-load := false
set export

justfile := justfile_directory() + "/.justfiles/voxl.justfile"
label := "com.jefftriplett.voxl"
plist := justfile_directory() + "/Library/LaunchAgents/com.jefftriplett.voxl.plist"
agent := env_var("HOME") + "/Library/LaunchAgents/com.jefftriplett.voxl.plist"
log := env_var("HOME") + "/.local/log/voxl.log"

# list all available recipes
[private]
@default:
    just --justfile {{ justfile }} --list

# format this justfile
[private]
@fmt:
    just --justfile {{ justfile }} --fmt

# run voxl from our LaunchAgent, so it starts at login and restarts when it exits
service-install:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "$(dirname "{{ log }}")" "$(dirname "{{ agent }}")"
    # a copy, not a link: launchd refuses to bootstrap a symlinked plist
    cp "{{ plist }}" "{{ agent }}"
    launchctl bootout "gui/$(id -u)/{{ label }}" 2>/dev/null || true
    launchctl bootstrap "gui/$(id -u)" "{{ agent }}"
    echo "voxl now runs as {{ label }}, log in {{ log }}"

# remove the voxl LaunchAgent
service-uninstall:
    #!/usr/bin/env bash
    set -euo pipefail
    launchctl bootout "gui/$(id -u)/{{ label }}" 2>/dev/null || true
    rm -f "{{ agent }}"

# restart the voxl LaunchAgent
@restart:
    launchctl kickstart -k "gui/$(id -u)/{{ label }}"

# stop the voxl LaunchAgent until the next login
@stop:
    launchctl bootout "gui/$(id -u)/{{ label }}"

# start the voxl LaunchAgent
@start:
    launchctl bootstrap "gui/$(id -u)" "{{ agent }}"

# wake the display, so voxl can capture it
@wake:
    caffeinate -u -t 3

# show the LaunchAgent state and the end of the log
@status:
    launchctl print "gui/$(id -u)/{{ label }}" 2>/dev/null | grep -E "state|pid|last exit" | head -4 || echo "{{ label }} is not loaded"
    tail -3 "{{ log }}" 2>/dev/null || echo "no log yet at {{ log }}"

# follow the voxl log
@log:
    tail -f "{{ log }}"
