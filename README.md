# dotfiles

My config files for Arch Linux (Hyprland) and WSL2. Symlinked into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/).

## Install

```sh
sudo pacman -S stow          # or: sudo apt install stow
git clone git@github.com:tuanpnt17/dotfiles.git
cd dotfiles
make install                 # nvim tmux zsh starship bin + wezterm
make desktop                 # Linux desktop only: hypr waybar ghostty ...
```

Want to see what it will do first? Add `DRYRUN=1`, e.g. `make install DRYRUN=1`.

## Commands

| Command | Does |
|---|---|
| `make install` | Link the core packages (and on WSL, fetch `win32yank.exe`) |
| `make desktop` | Link the desktop packages |
| `make <pkg>` | Link one package, e.g. `make nvim` |
| `make restow` | Re-link the core packages (fixes broken links) |
| `make uninstall` | Remove the core links |

## Packages

- **Core:** `nvim` (Neovim 0.12+, vim.pack) · `tmux` · `zsh` · `starship` · `bin` (`tms`, `wl-copy`, `wl-paste`) · `wezterm`
- **Desktop:** `bat` · `eza` · `ghostty` · `hypr` · `kitty` · `qutebrowser` · `waybar` · `yazi` · `zathura`
- **Not linked:** `docker/compose.yaml`

Theme: Catppuccin Mocha everywhere.

## Machine-specific config

Put private settings here (they are git-ignored):

- `~/.config/zsh/local.zsh` — work aliases, `NOTES_DIR` (Obsidian vault, default `~/vaults/personal`), `TMS_DIR` (projects, default `~/github.com`)
- `~/.config/nvim/local/init.lua` — DB connections, debugger targets

## Add a new package

1. Make the folder like it sits under `$HOME`: `mkdir -p foo/.config/foo`, move the config in.
2. Add `foo` to `HOME_PKGS` or `DESKTOP_PKGS` in the `Makefile`.
3. `make foo`.

## Good to know

- **wezterm on WSL is copied, not linked** (Windows can't follow WSL links). Edit `wezterm/.wezterm.lua`, then run `make wezterm`.
- **Clipboard on WSL:** `wl-copy` / `wl-paste` in `bin/` go to the Windows clipboard. Neovim calls `win32yank.exe` directly; if copy/paste in nvim breaks, run `make win32yank`.
