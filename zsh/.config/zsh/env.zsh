# ==== Core ====
export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH
export LANG=en_US.UTF-8

if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# ==== Dotnet ====
export DOTNET_ROOT=/usr/share/dotnet  # pacman dotnet-sdk
export PATH=$PATH:$HOME/.dotnet/tools
export PATH="$HOME/.aspire/bin:$PATH"
export ASPNETCORE_ENVIRONMENT=Development

# ==== Rust ====
export PATH="$HOME/.cargo/bin:$PATH"

# ==== Java ====
export JAVA_HOME=/usr/lib/jvm/default

# ==== Notes / tmux session picker (override in local.zsh) ====
export NOTES_DIR="$HOME/vaults/personal"
export TMS_DIR="$HOME/github.com"
