# Arch Linux (WSL2) bootstrap

Setup for the `archlinux` WSL distro. The Windows side (`..\windows\`) is already done:
it ships `~\.wslconfig` and points PowerShell's `DOCKER_HOST` at `tcp://localhost:2375`.

## Install

```sh
./install.sh   # idempotent; on a fresh distro run it, then `wsl --shutdown`, then run it again
```

- `pkglist` — repo + AUR packages, installed with `yay` (the script prints how to get it).
  Dev toolchains: Node 22 LTS + npm, .NET 10 (AUR `-bin`), rustup (+ `stable`), JDK 21 (use `./mvnw`).
- `wsl.conf` → `/etc/wsl.conf`: systemd on, no Windows `PATH`.
- `docker/daemon.json` → binds `tcp://127.0.0.1:2375`, reached from Windows via
  localhostForwarding. Don't add a `netsh portproxy` for 2375: it grabs the port and breaks this.
- `docker/override.conf` → systemd drop-in dropping `-H fd://` (conflicts with the `hosts` key).
- Git uses Git Credential Manager from Git for Windows (tokens in Windows Credential Manager,
  never `~/.git-credentials`); `useHttpPath` on dev.azure.com lets it find the org.
- Then `chsh` to zsh and `make install` at the repo root.

## TODO

1. *(Optional)* Share the Windows SSH agent through `npiperelay` + `socat`.
2. *(Optional)* `.gitattributes` at the repo root (`* text=auto eol=lf`, `*.ps1 text eol=crlf`)
   because the repo is edited from both Windows (`core.autocrlf=true`) and WSL.
