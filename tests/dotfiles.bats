#!/usr/bin/env bats
#
# Check that the installed dotfiles work. Run this after `mise bootstrap`.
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

# Fail and print the names of the commands that are not in PATH.
assert_commands() {
  login_shell "code=0
    for name in $*; do
      type -P \"\${name}\" >/dev/null || { echo \"missing: \${name}\"; code=1; }
    done
    exit \"\${code}\""
}

@test "dotfiles are linked" {
  login_shell 'mise dotfiles status --missing'
}

@test "command line tools are installed" {
  assert_commands bat dua emacs eza fd fzf jq nvim rg starship tmux yq zoxide
}

@test "languages are installed" {
  assert_commands cargo go java node ruby
}

@test "language servers are installed" {
  assert_commands bash-language-server gopls jsonnet-language-server ruby-lsp \
    rust-analyzer tombi tsc ty vscode-html-language-server \
    vscode-json-language-server yaml-language-server
}

@test "bash: ls alias uses eza" {
  login_shell '[[ "$(alias ls)" == *eza* ]]'
}

@test "readline: INPUTRC is readable" {
  login_shell '[[ -r "${INPUTRC}" ]]'
}

@test "git: configuration is loaded" {
  login_shell '[[ "$(git config pull.ff)" == only ]]'
}

@test "starship: prompt has no warnings" {
  login_shell 'out="$(starship prompt 2>&1 >/dev/null)"; echo "${out}"; [[ -z "${out}" ]]'
}

@test "tmux: configuration is loaded" {
  login_shell 'tmux -L dotfiles-test -f /dev/null new-session -d \; \
      source-file ~/.config/tmux/tmux.conf
    code=$?
    tmux -L dotfiles-test kill-server
    exit "${code}"'
}

@test "neovim: plugins are installed and theme is enabled" {
  login_shell 'nvim --headless +"PlugInstall --sync" +qa'
  login_shell 'nvim --headless +"if get(g:, \"colors_name\", \"\") !=# \"dracula\" | cquit | endif" +qa'
}

@test "neovim (vscode): configuration is loaded" {
  login_shell 'out="$(NVIM_APPNAME=nvim-vscode nvim --headless +qa 2>&1)"; echo "${out}"; [[ -z "${out}" ]]'
}

@test "emacs: configuration is loaded" {
  login_shell 'emacs -Q --batch -l tests/emacs.el'
}
