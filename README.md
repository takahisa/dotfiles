# dotfiles

[![lint-and-test](https://github.com/takahisa/dotfiles/actions/workflows/lint-and-test.yml/badge.svg)](https://github.com/takahisa/dotfiles/actions/workflows/lint-and-test.yml)

My dotfiles for macOS, Linux and Windows. [mise](https://mise.jdx.dev/) sets up
everything: packages, dotfiles and tools are all declared in [`mise.toml`](mise.toml).

## Setup

```sh
git clone git@github.com:takahisa/dotfiles.git ~/workspace/dotfiles
cd ~/workspace/dotfiles
./bin/mise bootstrap
```

On Windows, run `bin\mise.cmd bootstrap` instead.

`bin/mise` downloads a fixed version of mise and runs it, so you do not need to
install mise first. `mise bootstrap` installs the packages, links the dotfiles
and installs the tools. If a dotfile such as `~/.bashrc` already exists, add
`--force-dotfiles` to replace it. mise keeps a backup of the old file.

Run the same command again later to apply changes. It changes only what differs
from the config.

## Layout

| Path | Contents |
| --- | --- |
| `config/` | Files linked to `~/.config`, one link per file |
| `config/*/.*` | Files that must be in the home directory, such as `config/bash/.bashrc`. Each has its own entry in `mise.toml` |
| `config/*/*.{linux,macos,unix,windows}.*` | Files for one platform only. Each has its own entry in `mise.toml` |
| `tasks/` | mise tasks to develop this repository |
| `bin/` | Scripts that run a fixed version of mise |
| `hack/windows/` | Windows packages for Scoop |
| `.github/workflows/` | CI |

## Settings for one machine

Put settings for one machine only in these files. They are not in this
repository.

- `~/.bash_profile.local`
- `~/.bashrc.local`

## Development

```sh
mise run lint   # Check formatting and find problems
mise run fix    # Format files
mise run test   # Check that this machine is set up as the config says
```

mise installs the tools for these tasks from `[tools]` in `mise.toml`. The
tasks find their files by the `filetype` attribute in
[`.gitattributes`](.gitattributes). To check a new kind of file, add a pattern
there and a command to the tasks.

CI runs `mise bootstrap`, `mise run lint` and `mise run test` on macOS and Linux
for each push to `main`.
