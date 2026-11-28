#!/usr/bin/env bash
# Bootstrap the archlinux WSL distro. Idempotent: safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

pkgs() { sed 's/#.*//' "$1" | xargs; }

# 1. packages
if ! command -v yay >/dev/null; then
  cat >&2 <<'EOF'
!! yay is required (pkglist has AUR packages). Install it, then re-run this script:
   sudo pacman -S --needed git base-devel
   git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
   (cd /tmp/yay-bin && makepkg -si)
EOF
  exit 1
fi
yay -Syu --needed --noconfirm $(pkgs pkglist)

# 2. root-owned config (can't be stowed)
sudo install -Dm 644 wsl.conf /etc/wsl.conf
sudo install -Dm 644 docker/daemon.json /etc/docker/daemon.json
sudo install -Dm 644 docker/override.conf /etc/systemd/system/docker.service.d/override.conf

# 3. docker (systemd only runs once wsl.conf is live, i.e. after a WSL restart)
sudo usermod -aG docker "$USER"
if [ -d /run/systemd/system ]; then
  sudo systemctl daemon-reload
  sudo systemctl enable docker
  sudo systemctl restart docker
else
  sudo systemctl enable docker
  echo "!! systemd not running yet: run 'wsl --shutdown' from Windows, then re-run this script"
fi

# 4. git credentials via Git Credential Manager from Git for Windows
git config --global credential.helper '/mnt/c/Program\ Files/Git/ucrt64/bin/git-credential-manager.exe'
git config --global credential.https://dev.azure.com.useHttpPath true

# 5. rust toolchain (rustup itself comes from pkglist)
rustup toolchain list | grep -q stable || rustup default stable

# 6. shell + dotfiles
zsh_path=$(command -v zsh)
[ "$(getent passwd "$USER" | cut -d: -f7)" = "$zsh_path" ] || chsh -s "$zsh_path"
make -C ../.. install
