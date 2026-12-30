# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Personal dotfiles for an Arch Linux / Niri setup (Sway config kept for reference). All files in the repo root and `config/` subdirectories are symlinked into `$HOME` by `bootstrap.sh`.

## Bootstrap / installation

```sh
./bootstrap.sh              # base only
./bootstrap.sh <module>...  # opt-in, e.g. waybar nvim tmux
./bootstrap.sh -l | -n | -h # list, dry run, help
```

Opt-in by design. A bare run links only `BASE_FILES` (`.bashrc .bash_profile .inputrc .gitconfig .curlrc .wgetrc`) and enables `ssh-agent.socket` if the unit exists. Each module is linked only when named: `config/<app>/` → `~/.config/<app>`; `tmux` → `~/.tmux.conf` + `~/.tmux`; `claude` → `~/.claude/CLAUDE.md` (file-level, since `~/.claude/` is mostly runtime state); modules listed in `FILE_MODULES` (`niri`, `systemd`, `opencode`) live under `config/` like the rest but are linked file by file, because their `~/.config/<app>` also holds local state (niri's own `config.kdl`, which only adds `include "nuxy.kdl"`; systemd's enable symlinks; opencode's `opencode.json` and plugin installs). Enable the units by hand after linking. Existing files are moved to `<file>.<date>.backup`, never deleted; links already pointing into the repo are left alone, so re-running is safe. No network access: themes are committed, not downloaded.

A new `config/<app>/` directory is a module automatically. A module that needs a non-standard target goes in `EXTRA_MODULES` plus a `case` branch in `__module`.

## Repository layout

| Path | Purpose |
|------|---------|
| `.bashrc` / `.bash_profile` | Shell entry points; source files from `bash/` |
| `bash/*.bash` | Modular bash config: `config`, `prompt`, `paths`, `aliases`, `functions`, `completions` |
| `bin/` | Personal scripts added to `$PATH` via `bash/paths.bash` |
| `config/nvim/` | Neovim config — see `config/nvim/CLAUDE.md` for full architecture |
| `config/niri/nuxy.kdl` | Niri machine settings for nuxy, included by the local `config.kdl` (file-level) |
| `config/opencode/cli.json` | OpenCode TUI settings: Catppuccin theme (file-level; credentials stay in `~/.local/share/opencode`) |
| `config/systemd/user/` | User units started with the graphical session: swayidle, cliphist, udiskie, swaybg (file-level) |
| `config/sway/` | Sway WM config (legacy, not used on nuxy) |
| `config/waybar/` | Waybar (status bar) config + scripts, niri modules |
| `config/alacritty/` | Alacritty terminal config + Catppuccin themes |
| `config/foot/` | Foot terminal config |
| `config/fuzzel/` | Fuzzel launcher / dmenu (power menu, clipboard history) |
| `config/swaylock/` | Swaylock lock screen: Catppuccin indicator, image from the local `~/.local/state/lockscreen` symlink |
| `config/mako/` | Mako notification daemon config |
| `config/btop/` | Btop resource monitor config + themes |
| `tmux/` | Tmux config; plugins managed by TPM in `tmux/plugins/` |
| `claude/` | Global Claude Code instructions (`CLAUDE.md`); `settings.json` stays local |
| `git/` | Global gitignore and commit message template |

## Bash config load order

`.bashrc` sources `bash/*.bash` in this order: `config` → `prompt` → `paths` → `aliases` → `functions` → `completions`. Adding a new bash module means sourcing it explicitly in `.bashrc`.

## Neovim (`config/nvim/`)

Uses `vim.pack` — Neovim 0.12's native package manager. No lazy.nvim, packer, or rocks.nvim. Requires Neovim ≥ 0.12.

There is no build step. To test changes, restart Neovim or `:source %` on the changed file. For LSP changes, `:LspRestart` after sourcing. Mason auto-installs missing packages on startup; trigger manually with `:Mason` → `i` on a package.

Format Lua with `stylua` (installed via Mason). No project-level config file — stylua uses its defaults.

### Load order (`init.lua` is strict)

```
config.global      → leader key + netrw disable (must be first)
config.options     → vim.o / vim.opt settings
config.helpers     → defines _G.keymap and _G.plug (available everywhere after this)
config.keymaps     → base keymaps, no plugin deps
config.autocommands → base autocommands, no plugin deps
packs              → vim.pack.add() then loads themes/, then plugins/
```

Plugin configs in `lua/plugins/` and `lua/themes/` run after `vim.pack.add()` so all packs are on `runtimepath`.

### Two global helpers (`lua/config/helpers.lua`)

`_G.plug(pack_name, mod_name?)` — guards require with a `vim.pack.get()` active-check before calling `pcall(require, ...)`. Every plugin config file starts with this guard and returns early if nil.

`_G.keymap.{n,v,i}(key, fn, desc, bufnr?)` — thin wrapper around `vim.keymap.set`. The optional `bufnr` arg scopes the map to a buffer; used in `LspAttach` for buffer-local LSP keymaps.

### LSP (`lua/plugins/lsp/`)

Uses Neovim 0.12 native LSP — `vim.lsp.config[name]` + `vim.lsp.enable()`. No nvim-lspconfig.

- `packages.lua` — Mason package names to auto-install
- `servers.lua` — `vim.lsp.config[...]` definitions (one block per server)
- `init.lua` — Mason setup, diagnostic config, `LspAttach` autocmd (all buffer-local keymaps), then `require("plugins.lsp.servers")`

To add a server: add the Mason package name to `packages.lua`, add the `vim.lsp.config[...]` block to `servers.lua`, add the server name to the `vim.lsp.enable({...})` call at the bottom of `servers.lua`.

`rust_analyzer` is intentionally not in `packages.lua` — install via `rustup component add rust-analyzer` to stay in sync with the active toolchain.

### Plugin keymaps

Base keymaps (no plugin deps) live in `lua/config/keymaps.lua`. Plugin-specific keymaps are defined at the bottom of each plugin's config file (e.g., fzf pickers in `lua/plugins/fzf-lua.lua`, neo-tree toggle in `lua/plugins/neo-tree.lua`, LSP maps inside the `LspAttach` callback).

### Lock file

`nvim-pack-lock.json` is managed by `vim.pack` — do not edit manually.

## Tmux

Plugin manager: TPM (`tmux/plugins/tpm`). Install plugins on first launch with `prefix + I` (`prefix` = `Ctrl+a`). Reload config with `prefix + r`.
