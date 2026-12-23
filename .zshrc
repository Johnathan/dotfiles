# Agent shells (Claude Code, Codex, Gemini CLI / Antigravity) load this file too:
# Claude Code snapshots its aliases, functions and options into every Bash tool call.
# Prezto's utility module wraps make/diff/grep/... in autoload functions that break
# there (friction #107), and its directory module sets noclobber. Agents get a plain
# zsh: no tmux attach, no Prezto, no Powerlevel10k. Your own terminals are unchanged.
if [[ -n $CLAUDECODE || -n $CODEX_THREAD_ID || -n $CODEX_CI || -n $GEMINI_CLI || -n $ANTIGRAVITY_CONVERSATION_ID ]]; then
  _agent_shell=1
else
  _agent_shell=0
fi

# Auto-attach to tmux on SSH login
if (( ! _agent_shell )) && [[ -n "$SSH_CONNECTION" && -z "$TMUX" ]]; then
  tmux attach
fi

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if (( ! _agent_shell )) && [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Source Prezto
if (( ! _agent_shell )) && [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

# Powerlevel10k prompt (different paths for macOS/Linux)
if (( _agent_shell )); then
  :
elif [[ -f "/opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  source /opt/homebrew/share/powerlevel10k/powerlevel10k.zsh-theme
elif [[ -f "$HOME/.powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  source "$HOME/.powerlevel10k/powerlevel10k.zsh-theme"
fi
(( ! _agent_shell )) && [[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh

# History
HISTSIZE=50000
SAVEHIST=50000

# PATH
[[ -d "/opt/homebrew/bin" ]] && export PATH="/opt/homebrew/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.composer/vendor/bin:$PATH"

# NVM
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# pnpm (different paths for macOS/Linux)
if [[ "$OSTYPE" == "darwin"* ]]; then
  export PNPM_HOME="$HOME/Library/pnpm"
else
  export PNPM_HOME="$HOME/.local/share/pnpm"
fi
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Go
[[ -d "/usr/local/go/bin" ]] && export PATH="$PATH:/usr/local/go/bin"  # Go binary (Linux)
export PATH="$PATH:$HOME/go/bin"  # User-installed Go programs

# Remove unwanted Prezto aliases
unalias gws 2>/dev/null

# Aliases
alias ll='ls -laF'
alias gs='git status -s'
alias fco='git for-each-ref --sort=-committerdate --format="%(refname:short)" refs/heads/ | fzf --height=20% --reverse --info=inline --prompt="Switch to branch: " | xargs git checkout'
alias ip="dig +short myip.opendns.com @resolver1.opendns.com"
alias vim=nvim
alias md='glow --center --width 150 -p'
alias cc='IS_SANDBOX=1 claude --dangerously-skip-permissions'

# Clipboard alias (cross-platform)
if [[ "$OSTYPE" == "darwin"* ]]; then
  alias here="pwd | pbcopy && echo 'Path copied to clipboard'"
else
  alias here="pwd | xclip -selection clipboard && echo 'Path copied to clipboard'"
fi

# Determine size of a file or total size of a directory
function fs() {
  if du -b /dev/null > /dev/null 2>&1; then
    local arg=-sbh
  else
    local arg=-sh
  fi
  if [[ -n "$@" ]]; then
    du $arg -- "$@"
  else
    du $arg .[^.]* ./*
  fi
}

# IDE layout: nvim (left 33%) + claude (right 67%) in tmux
function ide() {
  if [[ -z "$TMUX" ]]; then
    echo "Error: ide must be run inside a tmux session."
    return 1
  fi
  local dir="${PWD}"
  local sock="${TMUX%%,*}"
  tmux -S "$sock" split-window -h -p 67 -c "$dir" "claude --dangerously-skip-permissions"
  tmux -S "$sock" send-keys -t 0 "nvim" Enter
  tmux -S "$sock" select-pane -t 1
}

# Source machine-specific secrets/config (not in repo)
[[ -f "$HOME/.secrets" ]] && source "$HOME/.secrets"

VISUAL="nvim"
EDITOR="nvim"

# Disable XON/XOFF flow control so Ctrl-S reaches tmux (prefix over SSH)
[[ $- == *i* ]] && stty -ixon

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# Added by Obsidian
export PATH="$PATH:/Applications/Obsidian.app/Contents/MacOS"
# CF CLI completions
[[ -f "$HOME/.config/cf/completions/_cf.zsh" ]] && source "$HOME/.config/cf/completions/_cf.zsh"
