dotfiles
====

[![Lint and Test](https://github.com/takahisa/dotfiles/actions/workflows/lint-and-test.yaml/badge.svg?branch=main)](https://github.com/takahisa/dotfiles/actions/workflows/lint-and-test.yaml?query=branch%3Amain)

## What's Inside

This dotfiles repository includes configurations for:

- bash (login shell)
- readline
- git
- tmux
- starship
- emacs
- vim / neovim (including VSCode Neovim)
- alacritty
- mise (languages and language servers)

It uses the [dracula theme](https://draculatheme.com/) for a unified dark mode experience.

## Installation

You need [Homebrew](https://brew.sh/) and [mise](https://mise.jdx.dev/).

1. Clone this repository:

```sh
mkdir -p ~/workspace
git clone https://github.com/takahisa/dotfiles ~/workspace/dotfiles
```

2. Run the installation:

```sh
cd ~/workspace/dotfiles
mise trust
mise bootstrap
```

The installation process will:

- Install the Homebrew formulae and casks defined in [mise.toml](mise.toml).
- Create symbolic links to the configuration files under the home directory.
- Install development tools.

See [INSTALL.md](INSTALL.md) for more details.

## Development

Files under the home directory are symbolic links to this repository, so your edits are used directly.
When you add or remove a file in `config/`, update the links:

```sh
mise run diff   # Show the changes
mise run apply  # Update the links
```

When you add a file, set its type in [.gitattributes](.gitattributes). The checks use it to find the files.

Before you commit, run the checks:

```sh
mise run format  # Format TOML, YAML, JSON, Emacs Lisp and Vim script
mise run lint    # ShellCheck, actionlint, file types, and TOML, YAML and JSON formats
mise run test    # Test the installed dotfiles, and Emacs Lisp and Vim script formats
```

`mise tasks` shows all tasks.

## License

[MIT License](LICENSE.md)
