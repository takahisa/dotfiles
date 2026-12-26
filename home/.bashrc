#!/bin/bash
# shellcheck disable=SC1091

# Skip the rest if the shell is non-interactive.
if [[ "${-}" != *i* ]]; then
  return
fi

export HISTSIZE="10000"
export HISTFILESIZE="50000"
export HISTCONTROL="erasedups"
export HISTIGNORE="ls:ll:la:pwd:exit:clear:history:h:c:r:q"


shopt -s no_empty_cmd_completion
shopt -s nullglob
shopt -s extglob
shopt -s dotglob
shopt -s histappend
shopt -s histreedit
shopt -s histverify
shopt -s checkwinsize

# Use eza instead of ls
if type eza >/dev/null 2>&1; then
  alias ls='LC_COLLATE=C eza --color=auto --group-directories-first'
elif command ls --group-directories-first /dev/null >/dev/null 2>&1; then
  alias ls='LC_COLLATE=C ls --color=auto --group-directories-first'
else
  alias ls='LC_COLLATE=C ls --color=auto'
fi

# Use bat instead of cat
if type bat >/dev/null 2>&1; then
  alias bat="bat --color=auto --theme Dracula"
  alias cat="bat -p"
fi

alias la='ls -a'
alias ll='ls -alH --classify=auto'

alias ..='cd ..'

alias cp='cp -i'
alias rm='rm -i'
alias mv='mv -i'

alias fd='fd --hidden --follow --exclude .git'
alias rg='rg --hidden --follow --glob "!.git"'


if type mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

# Bash does not create the directory for HISTFILE (set by mise).
if [[ -n "${HISTFILE}" && ! -d "${HISTFILE%/*}" ]]; then
  mkdir -p "${HISTFILE%/*}"
fi

if type starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi

if type fzf >/dev/null 2>&1; then
  eval "$(fzf --bash)"
fi

if type zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash --cmd cd)"
fi

# Load ~/.bashrc.local
if [[ -r "${HOME}/.bashrc.local" ]]; then
  source "${HOME}/.bashrc.local"
fi
