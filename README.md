# [Mathias's dotfiles][dotfiles]

> Config files to setup a system the way I want, hopefully useful also for others.

## Requirements

See [REQUIREMENTS.md](REQUIREMENTS.md).

## Installation

```sh
git clone https://github.com/bymathias/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
./bootstrap.sh              # base: .bashrc, .bash_profile, .inputrc, .gitconfig, .curlrc, .wgetrc
./bootstrap.sh waybar nvim  # one module at a time: config/<name> -> ~/.config/<name>
./bootstrap.sh niri systemd # file by file: nuxy.kdl and the session user units
./bootstrap.sh opencode     # file by file: cli.json (theme)
./bootstrap.sh -l           # list modules and what is linked
./bootstrap.sh -n foot      # dry run
```

Nothing is linked unless asked for. Existing files are moved to `<file>.<date>.backup`, never deleted; re-running is safe.

## Usage

See [USAGE.md](USAGE.md).

## License

The code is available under the [MIT LICENSE](LICENSE.txt).

## CI

[![ShellCheck](https://github.com/bymathias/dotfiles/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/bymathias/dotfiles/actions/workflows/shellcheck.yml)
[![LuaCheck](https://github.com/bymathias/dotfiles/actions/workflows/luacheck.yml/badge.svg)](https://github.com/bymathias/dotfiles/actions/workflows/luacheck.yml)
[![Gitleaks](https://github.com/bymathias/dotfiles/actions/workflows/gitleaks.yml/badge.svg)](https://github.com/bymathias/dotfiles/actions/workflows/gitleaks.yml)

<!-- Links -->

[dotfiles]: https://github.com/bymathias/dotfiles
