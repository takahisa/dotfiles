#!/usr/bin/env bats
#
# Check that the installation succeeded. Run this after `mise bootstrap`.
#
# Commands are in single quotes, because the shell that `login_shell` starts
# expands them.
# shellcheck disable=SC2016

setup() {
  cd "${BATS_TEST_DIRNAME}/.." || return 1
}

# Run a command in an interactive login shell, as a terminal does.
# Close file descriptor 3, because Bats waits for all processes that have it.
login_shell() {
  bash -lic "$1" </dev/null 3>&-
}

@test "mise: packages, dotfiles and tools are installed" {
  login_shell 'mise bootstrap status --missing'
}

@test "bash: mise is activated" {
  login_shell '[[ "$(type -t mise)" == function ]]'
}

@test "bash: starship is activated" {
  login_shell '[[ "${PROMPT_COMMAND[*]}" == *starship_precmd* ]]'
}

@test "bash: fzf is activated" {
  login_shell '[[ "$(type -t __fzf_history__)" == function ]]'
}

@test "bash: zoxide is activated" {
  login_shell '[[ "$(type -t cd)" == function && "$(type -t __zoxide_z)" == function ]]'
}

@test "tmux: starts with the configuration" {
  login_shell 'tmux -L dotfiles-test -f /dev/null new-session -d \; \
      source-file ~/.config/tmux/tmux.conf
    code=$?
    tmux -L dotfiles-test kill-server
    exit "${code}"'
}

@test "neovim: PlugInstall succeeds" {
  login_shell 'nvim --headless +"PlugInstall --sync" +qa'
  # PlugInstall does not return an error, so check the plugin directories.
  login_shell 'nvim --headless \
    +"if empty(g:plugs) || !empty(filter(values(g:plugs), \"!isdirectory(v:val.dir)\")) | cquit | endif" +qa'
}

@test "emacs: starts and installs packages" {
  # use-package reports errors as warnings, so check the output too.
  login_shell 'set -o pipefail
    emacs --batch -f package-activate-all \
      -l ~/.config/emacs/early-init.el -l ~/.config/emacs/init.el 2>&1 |
      tee /dev/stderr | { ! grep -F "Error (use-package)" >/dev/null; }'
}
