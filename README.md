# dotfiles

Personal dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/).
Works on Arch Linux (Hyprland desktop) and WSL2. Clone anywhere — the Makefile
uses its own directory.

## Layout

```
dotfiles/
├── nvim/      .config/nvim       (vim.pack, Neovim 0.12+) + .ideavimrc
├── tmux/      .tmux.conf
├── zsh/       .zshrc, .zshenv, .config/zsh/{env,omz,prompt,aliases,functions}.zsh
├── starship/  .config/starship.toml
├── bin/       .local/bin/{wl-copy,wl-paste,tms}
├── wezterm/   .wezterm.lua       (one file, branches on Windows vs Linux)
├── desktop packages: bat eza ghostty hypr kitty qutebrowser waybar yazi zathura
├── scripts/   pomodoro / obsidian helpers (not stowed)
└── docker/    compose.yaml       (not stowed)
```

## Machine-specific config (not in git)

| File | Loaded by | Use for |
|---|---|---|
| `~/.config/zsh/local.zsh` | end of `.zshrc` | work aliases/paths, `NOTES_DIR`, `TMS_DIR` overrides |
| `~/.config/nvim/local/init.lua` | end of `init.lua` | DB connection strings, dap attach targets |

Both live inside folded stow symlinks, so they physically sit in the repo —
they're listed in `.gitignore`. Nothing employer-specific belongs in the repo.

`NOTES_DIR` (default `~/vaults/personal`) is the Obsidian vault used by
obsidian.nvim and tmux `prefix o`. `TMS_DIR` (default `~/github.com`) is
what `tms` / tmux `prefix f` lists.

## Usage

```sh
make install      # stow core packages + wezterm (+ win32yank on WSL)
make desktop      # stow Linux desktop packages
make nvim         # stow one package
make wezterm      # WSL: copy -> Windows home (override WIN_HOME=...), Linux: stow
make win32yank    # fetch the clipboard fallback binary -> ~/.local/bin
make restow       # re-link core packages (fixes drifted/renamed links)
make uninstall    # remove core symlinks
make install DRYRUN=1   # preview the stow steps
```

## Adding a new stow package

1. `mkdir -p <pkg>/<path-under-target>` and move the real config in.
2. Add it to `HOME_PKGS` or `DESKTOP_PKGS` in the `Makefile`.
3. `make <pkg> DRYRUN=1` to preview, then `make <pkg>`.

## Notes / caveats

- `nvim/.config/nvim` is stowed as a **single directory symlink** (tree folding),
  so everything inside it — including the built-in `vim.pack` lock
  (`nvim-pack-lock.json`) — is live through the link.
- **wezterm is a copy, not a link.** Editing the Windows copy directly won't
  update the repo; edit `wezterm/.wezterm.lua` and run `make wezterm`.
- Logs (`*.log`, `.nvimlog`) are git-ignored.

## Clipboard on WSL2

`bin/.local/bin/wl-{copy,paste}` are shims that put the *Windows* clipboard
behind the familiar `wl-clipboard` names. They shadow `/usr/bin/wl-copy` on
`PATH`, and pick a backend at run time:

1. **Real `wl-clipboard` over WSLg** (`/usr/bin/wl-copy`, absolute path — the
   shim must never call `wl-copy` by name or it recurses). WSLg bridges its
   Wayland clipboard to Windows, so this reaches the same clipboard as
   win32yank, natively UTF-8 and without spawning a Windows process
   (~4ms vs ~220ms).
2. **`win32yank.exe`** — used when there is no WSLg session (WSLg disabled in
   `.wslconfig`, or a bare `ssh` into WSL), where backend 1 exits 1.

The shims normalize line endings themselves (LF→CRLF on copy, CRLF→LF on paste)
because **WSLg passes the clipboard through verbatim** while `win32yank -i
--crlf` / `-o --lf` convert. Without that, a paste into a Windows app would
depend on which backend happened to run. They also trim one trailing newline on
copy (`some-cmd | wl-copy` otherwise pastes a stray line break — use
`--no-trim` for exact bytes) and append one on paste unless `-n`.

- **win32yank is not tracked here** — it's a 1.1M PE binary. `make win32yank`
  fetches a pinned release, checks its SHA-256, and installs it to
  `~/.local/bin`. It's a no-op if the right version is already there.
- **nvim does not use the shims.** `vim.g.clipboard` in `nvim/.config/nvim/lua/
  config/options.lua` execs `win32yank.exe` directly, so nvim has no WSLg
  fallback: if that binary goes missing, nvim's `+` register breaks even though
  the shell shims keep working. Run `make win32yank` to restore it.
