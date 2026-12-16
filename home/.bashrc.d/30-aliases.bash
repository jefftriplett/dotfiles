# shellcheck shell=bash

# node/bun scripts
alias alex="bunx alex"
alias all-contributors-cli="bunx all-contributors-cli"
alias codeowners-enforcer="bunx codeowners-enforcer"
alias embedme="bunx embedme"
alias gitignore="bunx gitignore"
alias nanoprobe="bunx nanoprobe"
alias npkill="bunx npkill"
alias npm-check="bunx npm-check"
alias okimdone="bunx okimdone"
alias readme-md-generator="bunx readme-md-generator"
alias vmd="bunx vmd"

# setup AI/LLM/Mise aliases
# claude and codex run without prompts from their own config files:
# ~/.claude/settings.json (defaultMode bypassPermissions) and
# ~/.codex/config.toml (approval_policy never, sandbox_mode danger-full-access).
alias claude-agents="mise run claude-agents"
# pick up the most recent conversation in this folder
alias claude-continue="claude --continue"
alias codex-continue="codex resume --last"
# choose an earlier conversation from a list
alias claude-resume="claude --resume"
alias codex-resume="codex resume"
# alias copilot="mise run copilot"
alias git-commit-msg-auto="mise run llm:git-commit-msg-auto"
alias git-commit-msg="mise run llm:git-commit-msg"
alias vt-claude="mise run claude"

# Claude Code Model Switcher Aliases (ccx via bun)
alias ccg='ccx --model=glm-4.7'
alias ccg46='ccx --model=glm-4.6'
alias ccg45='ccx --model=glm-4.5'
alias ccf='ccx --model=glm-4.5-air'
alias ccm='ccx --model=MiniMax-M2.1'

# everything else
alias cat="bat -p"
alias chrome="/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome"
alias gam="~/bin/gam/gam"
alias gist="gist -p"
alias got="git"
alias gt="gittower"
alias nw="~/node_modules/nwjs/nwjs.app/Contents/MacOS/nwjs"
alias outdated="brew update; brew outdated; brew cask outdated; mas outdated"
alias pycharm='open -na "PyCharm.app" --args'
alias subl="/Applications/Sublime\ Text.app/Contents/SharedSupport/bin/subl"
alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
