# dotfiles

My config files for Arch Linux (Hyprland) and WSL2. Symlinked into `$HOME` with [GNU Stow](https://www.gnu.org/software/stow/).
Windows apps and PowerShell setup live in `scripts/windows/` (see [Windows](#windows)); Arch WSL bootstrap lives in `scripts/archlinux/`.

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

- **Core:** `nvim` (Neovim 0.12+, vim.pack) · `tmux` · `zsh` · `starship` · `bin` (`tms`, `wl-copy`, `wl-paste`) · `wezterm` · `lazygit` · `claude` (`~/.claude` settings, CLAUDE.md, agents, commands, hooks, skills)
- **Desktop:** `bat` · `eza` · `ghostty` · `hypr` · `kitty` · `qutebrowser` · `waybar` · `yazi` · `zathura`
- **Not linked:** `docker/compose.yaml` · `scripts/windows/` (see below) · `scripts/archlinux/` (WSL bootstrap)

Theme: Catppuccin Mocha everywhere.

## Windows

Fresh Windows install, in PowerShell **as Administrator**:

```powershell
winget install Git.Git                                   # then reopen the terminal
git clone https://github.com/tuanpnt17/dotfiles.git ~\dotfiles
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
~\dotfiles\scripts\windows\Install-Apps.ps1 -DryRun      # preview
~\dotfiles\scripts\windows\Install-Apps.ps1              # install apps via winget
pwsh ~\dotfiles\scripts\windows\Setup-Config.ps1         # restore config (new terminal)
wsl --install -d archlinux                               # then follow scripts/archlinux/
```

Clone to `~\dotfiles` exactly: GlazeWM starts `%USERPROFILE%\dotfiles\scripts\windows\tools\tacky-borders.exe`.

| Script | Does |
|---|---|
| `Install-Apps.ps1` | Install apps with winget, grouped by category; skips what's installed. `-Category CLI,DevTools` to pick groups. Sets `JAVA_HOME`. |
| `Setup-Config.ps1` | Install PowerShell modules + CaskaydiaCove Nerd Font, download tacky-borders, copy `scripts/windows/config/` into place. `-Force` to overwrite (keeps `.bak`). |
| `Setup-Config.ps1 -Backup` | Copy this machine's config back into `scripts/windows/config/`. Check `git diff` before committing. |

What `scripts/windows/config/` holds:

- `powershell/` → `~\.config\powershell\` (`user_profile.ps1`, oh-my-posh theme)
- `powershell-profile/` → folder of `$PROFILE` (profile, `powershell.config.json`)
- `windows-terminal/` → Windows Terminal `settings.json`
- `glazewm/` → `~\.glzr\glazewm\config.yaml`
- `tacky-borders/` → `~\.config\tacky-borders\config.yaml`
- `wsl/` → `~\.wslconfig` (WSL2 memory/CPU, `localhostForwarding`; apply with `wsl --shutdown`)

`tacky-borders` isn't on winget: `Setup-Config.ps1` downloads the latest release from [luke-you/tacky-borders](https://github.com/luke-you/tacky-borders) into `scripts/windows/tools/` (git-ignored) and checks its SHA256. Run with `-Force` to update it (close tacky-borders first).

Add a tool: put its file under `scripts/windows/config/`, add one line to `$Mappings` in `Setup-Config.ps1`.

Prerequisites and options are in the notes at the top of each script (`Get-Help .\Install-Apps.ps1 -Full`). `DOCKER_HOST` points at `tcp://localhost:2375` (dockerd in WSL, reached via `localhostForwarding`).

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
