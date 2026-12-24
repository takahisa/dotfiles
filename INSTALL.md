Getting Started
====

## Supported Platforms

### macOS

- Apple silicon
- [Must meet Homebrew requirements for macOS](https://docs.brew.sh/Installation#macos-requirements)

> [!NOTE]
> mise skips Homebrew formulae on Intel Macs, so they are not supported.

### Linux

- Ubuntu 24.04 and 26.04 (x86-64)
- [Must meet Homebrew requirements for Linux](https://docs.brew.sh/Homebrew-on-Linux#requirements)

> [!NOTE]
> Other distributions are not tested, and some settings are only for macOS.

## Prerequisites

- Bash as your login shell
  - **This dotfiles configuration only supports bash.**
  - Other shells (zsh, fish, etc.) are not supported.
- [Homebrew](https://brew.sh/)
  - mise can install formulae without Homebrew, but `.bash_profile` needs the `brew` command to set `PATH`.
- [mise](https://mise.jdx.dev/getting-started.html)

On Ubuntu, install these packages before Homebrew:

```sh
sudo apt-get update
sudo apt-get install build-essential ca-certificates curl file git procps
```

> [!NOTE]
> Homebrew needs these packages. Node.js also needs `libatomic1`, which `build-essential` installs.

## Installation

1. Clone this repository:

```sh
mkdir -p ~/workspace
git clone https://github.com/takahisa/dotfiles ~/workspace/dotfiles
cd ~/workspace/dotfiles
```

2. Trust the configuration, and preview the changes:

```sh
mise trust
mise bootstrap --dry-run
```

3. Run the installation:

```sh
mise bootstrap
```

The installation process will:

1. Install the Homebrew formulae and casks in `[bootstrap.packages]` of [mise.toml](mise.toml).
1. Create the symbolic links in `[dotfiles]` of [mise.toml](mise.toml).
1. Install the tools in `[tools]`.

> [!NOTE]
> The installation process may ask for your password, because some steps need sudo privileges.

4. Reload your shell, and install the remaining tools:

```sh
exec "${SHELL}" -l
mise install
```

This makes sure that the languages and language servers in [home/.config/mise/config.toml](home/.config/mise/config.toml) are installed.

### Existing Configuration Files

If a configuration file already exists, mise stops and does not overwrite it.
Back up the files in the error message, move them away, and run `mise bootstrap` again.
For example, Ubuntu creates `~/.bashrc` for new users.

> [!WARNING]
> `mise bootstrap --force-dotfiles` overwrites existing files.
> Please back up your existing configuration files before you use it.

### Moving the Repository

The symbolic links contain the path of this repository.
If you move it, run `mise dotfiles apply` in the new location.

> [!WARNING]
> `mise dotfiles apply` can remove links that it created from another copy of this repository.
> `mise dotfiles diff` does not show these links.

## Local Configurations

Use these files for settings that you need on only one machine. They are optional, and this repository does not include them.

| Path | Loaded by |
| --- | --- |
| `~/.bash_profile.local` | `~/.bash_profile` |
| `~/.bashrc.local` | `~/.bashrc` |
| `~/.config/git/config.local` | `~/.config/git/config` |

### Git User

Git does not guess your name and email address, because `user.useConfigOnly` is enabled.
Set them before you make a commit:

```sh
git config --file ~/.config/git/config.local user.name "Your Name"
git config --file ~/.config/git/config.local user.email "you@example.com"
```
