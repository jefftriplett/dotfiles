# shellcheck shell=bash

# Claude Code on macOS keeps its login in the Keychain. Shells started
# over SSH (hc, herdr remote panes) can't read a locked Keychain, so
# Claude falls back to a second login in ~/.claude/.credentials.json
# that expires on its own schedule and keeps asking for /login.
#
# In those shells, use the long-lived `claude setup-token` token. It
# lives outside git in ~/.config/claude/oauth-token (chmod 600). It
# can't load claude.ai connectors or Remote Control, so shells that can
# read the Keychain keep the normal login.
[[ "$(uname)" == "Darwin" ]] || return 0
[[ -r "${HOME}/.config/claude/oauth-token" ]] || return 0

if ! security show-keychain-info "${HOME}/Library/Keychains/login.keychain-db" &>/dev/null; then
    CLAUDE_CODE_OAUTH_TOKEN="$(<"${HOME}/.config/claude/oauth-token")"
    export CLAUDE_CODE_OAUTH_TOKEN
fi
