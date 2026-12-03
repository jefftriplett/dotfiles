# ----------------------------------------------------------------
# macOS recipes
# ----------------------------------------------------------------

set dotenv-load := false
set export

justfile := justfile_directory() + "/.justfiles/macos.justfile"

# list all available recipes
[private]
@default:
    just --justfile {{ justfile }} --list

# format this justfile
[private]
@fmt:
    just --justfile {{ justfile }} --fmt

# ----------------------------------------------------------------
# Time Machine recipes
# ----------------------------------------------------------------

# boost Time Machine backup speed by increasing IO priority
@timemachine-boost:
    # bump IO priority to finish more quickly
    # https://apple.stackexchange.com/questions/382772/time-machine-in-the-cleaning-up-state-forever

    sudo sysctl debug.lowpri_throttle_enabled=0

# restore normal IO priority after Time Machine backup completes
@timemachine-boost-complete:
    # once done
    sudo sysctl debug.lowpri_throttle_enabled=1

# delete specific Time Machine backups
@timemachine-delete +ARGS:
    sudo tmutil delete {{ ARGS }}

# list all Time Machine backups
@timemachine-list:
    sudo tmutil listbackups

# ----------------------------------------------------------------
# Xcode
# ----------------------------------------------------------------

# install Xcode command line tools
@xcode-bootstrap:
    if ! xcode-select -p >/dev/null 2>&1; then xcode-select --install; fi

# upgrade Xcode command line tools by removing and reinstalling
@xcode-upgrade:
    sudo rm -rf /Library/Developer/CommandLineTools
    just --justfile {{ justfile }} xcode-bootstrap

# ----------------------------------------------------------------
# Default applications (duti)
# ----------------------------------------------------------------

# set default applications for file types using duti
@duti-setup:
    brew install duti

    # 3D printing
    duti -s com.bambulab.bambu-studio .stl all
    duti -s com.bambulab.bambu-studio .3mf all

# ----------------------------------------------------------------
# Screenshots
# ----------------------------------------------------------------

screenshots_dir := env_var("HOME") + "/Screenshots"

# save new screenshots to ~/Screenshots, the Syncthing folder shared by every Mac
screenshots-setup:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "{{ screenshots_dir }}"
    defaults write com.apple.screencapture location -string "{{ screenshots_dir }}"
    killall SystemUIServer
    echo "screenshots now save to $(defaults read com.apple.screencapture location)"
    # Finder litter stays local; (?d) lets a remote delete remove the folder anyway
    if [[ ! -f "{{ screenshots_dir }}/.stignore" ]]; then
        printf '%s\n' "// local to this Mac" "(?d).DS_Store" > "{{ screenshots_dir }}/.stignore"
        echo "wrote {{ screenshots_dir }}/.stignore"
    fi
    config="${HOME}/Library/Application Support/Syncthing/config.xml"
    if grep -q "path=\"{{ screenshots_dir }}\"" "${config}" 2>/dev/null; then
        echo "Syncthing shares {{ screenshots_dir }}"
    else
        echo "Syncthing does not share {{ screenshots_dir }} yet: accept the Screenshots folder (ywkxz-afz5t) from another Mac in the Syncthing GUI"
    fi

# move screenshots that landed on the Desktop into ~/Screenshots (never overwrites)
screenshots-sweep:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "{{ screenshots_dir }}"
    shopt -s nullglob nocaseglob
    moved=0
    removed=0
    kept=0
    for f in "${HOME}"/Desktop/Screenshot*.png "${HOME}"/Desktop/Screen\ Shot*.png "${HOME}"/Desktop/CleanShot*.png "${HOME}"/Desktop/Screen\ Recording*.mov; do
        dest="{{ screenshots_dir }}/$(basename "${f}")"
        if [[ ! -e "${dest}" ]]; then
            mv "${f}" "${dest}" && moved=$((moved + 1))
        elif cmp -s "${f}" "${dest}"; then
            # a copy, such as a dragged thumbnail; ~/Screenshots already has it
            rm "${f}" && removed=$((removed + 1))
        else
            echo "kept ${f}: a different file with that name is in {{ screenshots_dir }}"
            kept=$((kept + 1))
        fi
    done
    echo "moved ${moved}, removed ${removed} duplicate(s), kept ${kept} in {{ screenshots_dir }}"

# ----------------------------------------------------------------
# Menu bar
# ----------------------------------------------------------------

# restart the processes that draw the menu bar; pass "codexbar" to also relaunch CodexBar
menubar-reset *APPS:
    #!/usr/bin/env bash
    set -euo pipefail
    # macOS relaunches both right away; menu bar extras live in ControlCenter
    killall SystemUIServer ControlCenter
    for app in {{ APPS }}; do
        case "${app}" in
            codexbar)
                pkill -x CodexBar || true
                sleep 1
                open -b com.steipete.codexbar
                echo "relaunched CodexBar"
                ;;
            *) echo "unknown app: ${app}" >&2; exit 1 ;;
        esac
    done
    echo "menu bar reset"

# ----------------------------------------------------------------
# Sublime Text
# ----------------------------------------------------------------

HOST := `hostname -s`
sublime_user := env_var("HOME") + "/Library/Application Support/Sublime Text/Packages/User"
sublime_repo := justfile_directory() + "/.config/sublime-text"

# link the Sublime Text settings into Packages/User; a Preferences.<Host> overlay is merged in
sublime-link:
    #!/usr/bin/env bash
    set -euo pipefail
    mkdir -p "{{ sublime_user }}"
    prefs="Preferences.sublime-settings"
    overlay="{{ sublime_repo }}/Preferences.{{ HOST }}.sublime-settings"
    dst="{{ sublime_user }}/${prefs}"
    generated_prefs() {
        head -1 "${dst}" | grep -q '^// Generated by `just macos::sublime-link`:'
    }
    if [[ -f "${overlay}" ]]; then
        # a generated real file, not a link: the shared file plus this machine's keys
        if [[ -e "${dst}" && ! -L "${dst}" ]] && ! generated_prefs; then
            echo "kept local ${prefs}; compare with: just macos::sublime-diff"
        else
            tmp=$(mktemp "${dst}.XXXXXX")
            trap 'rm -f "${tmp}"' EXIT
            uv run --quiet --with json5 "{{ sublime_repo }}/merge.py" "{{ sublime_repo }}/${prefs}" "${overlay}" "${tmp}"
            mv -f "${tmp}" "${dst}"
            echo "generated ${prefs} with the {{ HOST }} overlay"
        fi
    else
        src="{{ sublime_repo }}/${prefs}"
        if [[ -L "${dst}" ]]; then
            ln -sfn "${src}" "${dst}"; echo "relinked ${prefs}"
        elif [[ -e "${dst}" ]]; then
            if generated_prefs; then
                rm "${dst}"; ln -s "${src}" "${dst}"; echo "linked ${prefs} (overlay removed)"
            else
                echo "kept local ${prefs}; compare with: diff \"${dst}\" \"${src}\""
            fi
        else
            ln -s "${src}" "${dst}"; echo "linked ${prefs}"
        fi
    fi
    name="Package Control.sublime-settings"
    src="{{ sublime_repo }}/${name}"
    dst="{{ sublime_user }}/${name}"
    if [[ -L "${dst}" ]]; then
        ln -sfn "${src}" "${dst}"; echo "relinked ${name}"
    elif [[ -e "${dst}" ]]; then
        echo "kept local ${name}; compare with: diff \"${dst}\" \"${src}\""
    else
        ln -s "${src}" "${dst}"; echo "linked ${name}"
    fi

# show how the local Sublime Text settings differ from the dotfiles
sublime-diff:
    #!/usr/bin/env bash
    for name in "Preferences.sublime-settings" "Package Control.sublime-settings"; do
        echo "== ${name}"
        diff "{{ sublime_user }}/${name}" "{{ sublime_repo }}/${name}" && echo "identical"
    done
