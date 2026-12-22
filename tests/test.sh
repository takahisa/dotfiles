#!/bin/bash
#
# Check that the installed dotfiles work. Run this after `mise bootstrap`.
#
# Commands are in single quotes, because the shell that `check` starts expands them.
# shellcheck disable=SC2016

set -u

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

failed=0

# Run a command in an interactive login shell, as a terminal does.
check() {
  local name="$1" output
  if output="$(bash -lic "$2" 2>&1 </dev/null)"; then
    printf 'ok      %s\n' "${name}"
  else
    printf 'FAILED  %s\n%s\n' "${name}" "${output}"
    failed=1
  fi
}

check "dotfiles are linked" 'mise dotfiles status --missing'

for name in \
  bat dua emacs eza fd fzf jq nvim rg starship tmux yq zoxide \
  cargo go java node ruby \
  bash-language-server gopls jsonnet-language-server ruby-lsp rust-analyzer \
  tombi tsc ty vscode-html-language-server vscode-json-language-server \
  yaml-language-server; do
  check "command: ${name}" "type -P ${name}"
done

check "bash: ls alias uses eza" '[[ "$(alias ls)" == *eza* ]]'
check "readline: INPUTRC is readable" '[[ -r "${INPUTRC}" ]]'
check "git: configuration is loaded" '[[ "$(git config --global pull.ff)" == only ]]'
check "starship: prompt has no warnings" \
  'out="$(starship prompt 2>&1 >/dev/null)"; printf "%s" "${out}"; [[ -z "${out}" ]]'
check "tmux: configuration is loaded" \
  'tmux -L dotfiles-test -f /dev/null new-session -d \; source-file ~/.config/tmux/tmux.conf; code=$?
   tmux -L dotfiles-test kill-server; exit "${code}"'
check "neovim: plugins are installed" 'nvim --headless +"PlugInstall --sync" +qa'
check "neovim: theme is enabled" \
  'nvim --headless +"if get(g:, \"colors_name\", \"\") !=# \"dracula\" | cquit | endif" +qa'
check "neovim (vscode): configuration is loaded" \
  'out="$(NVIM_APPNAME=nvim-vscode nvim --headless +qa 2>&1)"; printf "%s" "${out}"; [[ -z "${out}" ]]'
check "emacs: configuration is loaded" 'emacs -Q --batch -l tests/test.el'

exit "${failed}"
