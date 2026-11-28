# Arch Linux (WSL2) bootstrap

Setup for the `archlinux` WSL distro. The Windows side (`..\windows\`) is already done:
it ships `~\.wslconfig` and points PowerShell's `DOCKER_HOST` at `tcp://localhost:2375`.

## TODO (to be built from inside WSL)

1. **`/etc/wsl.conf` in the repo** — store it here as `wsl.conf` and install it with
   `sudo install -m 644` (root-owned, so it can't be stowed). Current content:
   ```ini
   [boot]
   systemd=true

   [interop]
   appendWindowsPath = false
   ```
2. **Package list + install script** — a `pkglist` / `install.sh` for pacman:
   stow, zsh, neovim, tmux, starship, git, docker, docker-compose, socat, wslu, fzf,
   ripgrep, fd, bat, eza, lazygit, ... Then `systemctl enable --now docker`, `chsh -s /bin/zsh`,
   `make install`.
3. **Docker daemon config** — store `/etc/docker/daemon.json` here. Today it binds
   `tcp://0.0.0.0:2375` (no auth, and Windows firewall is off in `.wslconfig`).
   Change it to `tcp://127.0.0.1:2375`, then check that `docker version` still works from
   Windows PowerShell (`DOCKER_HOST=tcp://localhost:2375` via localhostForwarding).
   Note: the systemd drop-in that drops `-H fd://` must stay (the `hosts` key conflicts with `-H`).
4. **Git credentials** — `credential.helper` is currently `store` (token in plaintext in
   `~/.git-credentials`). Use Git Credential Manager from Git for Windows instead:
   `/mnt/c/Program Files/Git/mingw64/bin/git-credential-manager.exe`, then delete
   `~/.git-credentials`.
5. *(Optional)* Share the Windows SSH agent through `npiperelay` + `socat`.
6. *(Optional)* `.gitattributes` at the repo root (`* text=auto eol=lf`, `*.ps1 text eol=crlf`)
   because the repo is edited from both Windows (`core.autocrlf=true`) and WSL.
