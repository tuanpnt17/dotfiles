# ==== System ====
alias lzd="lazydocker"
alias lg="lazygit"
alias b="bat"
alias y="yazi"
alias vim="nvim"
alias v="nvim"
alias ls='eza -lh --group-directories-first --icons=auto'
alias ll='ls -a'
alias lt='eza --tree --level=2 --long --icons --git'
alias lta='lt -a'
alias ff="fzf --preview 'bat --style=numbers --color=always {}'"
alias img='wslview'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias cr="cargo run"

# ==== Dotfiles ====
alias sz="source ~/.zshrc"

# ==== Git ====
alias git="lgtm"
alias gn="gitnexus analyze --index-only --drop-embeddings"
alias noskip='git ls-files -v | grep '^S' | cut -c3- | tr '\n' '\0' | xargs -0 git update-index --no-skip-worktree'

# ==== Agents ====
alias cl='claude'
alias mdclip="nvim +'put +' +'set ft=markdown'"
