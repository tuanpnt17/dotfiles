# Config lives in ~/.config/zsh/ — loaded in this order.
for f in env omz prompt aliases functions; do
  source "$HOME/.config/zsh/$f.zsh"
done
unset f

# Machine-specific overrides (work aliases, paths, secrets) — gitignored.
[ -f "$HOME/.config/zsh/local.zsh" ] && source "$HOME/.config/zsh/local.zsh"
