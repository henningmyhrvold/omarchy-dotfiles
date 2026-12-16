# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your oh-my-zsh installation.
export ZSH=/usr/share/oh-my-zsh/

ZSH_THEME="powerlevel10k/powerlevel10k"

alias v='nvim'

plugins=(git zsh-autosuggestions)

bindkey '^ ' autosuggest-accept

ZSH_CACHE_DIR=$HOME/.cache/oh-my-zsh
if [[ ! -d $ZSH_CACHE_DIR ]]; then
  mkdir -p $ZSH_CACHE_DIR
fi

source $ZSH/oh-my-zsh.sh

# Pass unmatched wildcards through like bash, so `scp host:dir/* .` works unquoted
setopt no_nomatch

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

source ~/.zsh_profile

HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt appendhistory

# fzf integration
if [[ -x /usr/bin/fzf ]]; then
  source <(fzf --zsh)
fi

# Use Omarchy's package location and activate the tools for zsh explicitly.
export OMARCHY_PATH="${OMARCHY_PATH:-/usr/share/omarchy}"
[[ ! -r "$OMARCHY_PATH/default/bash/aliases" ]] || source "$OMARCHY_PATH/default/bash/aliases"
# Omarchy's herdr layouts (hdl, hds, hdlm, hsl) and worktree helpers. They are
# bash functions, so load them in ksh mode (hsl needs 0-indexed arrays). The
# worktree helpers are named ga/gd, which would replace the git plugin's
# `git add`/`git diff`, so they become wta (add) and wtd (delete) here.
() {
  local fns="$OMARCHY_PATH/default/bash/fns" saved
  [[ -r $fns/herdr ]] && emulate ksh -c "source ${(q)fns}/herdr"
  if [[ -r $fns/worktrees ]]; then
    saved=$(alias -L ga gd)
    unalias ga gd 2>/dev/null
    emulate ksh -c "source ${(q)fns}/worktrees"
    functions -c ga wta
    functions -c gd wtd
    unfunction ga gd
    eval "$saved"
  fi
}
alias ls='eza -a --group-directories-first --icons=auto'
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# Go environment
export GOPATH="$HOME/go"
export GOBIN="$GOPATH/bin"
# Quattro's lazy agent shims and mise own tool resolution.
typeset -U path
path=("$HOME/.local/bin" "$GOBIN" $path)
(( $+commands[mise] )) && eval "$(mise activate zsh)"
