ds() {
  ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic \
  ANTHROPIC_AUTH_TOKEN="$(pass show agent/deepseek)" \
  ANTHROPIC_MODEL=deepseek-v4-pro \
  claude "$@"
}

# Draw a Mermaid diagram as text. Without a file, draws the one last copied with /copy in Claude Code.
mmd() {
  # Not a pipe: node resets the terminal when it ends, and less would then not get the arrow keys.
  local drawing
  drawing=$(node ~/.local/share/mmd/view.mjs "${1:-/tmp/claude-1000/copy.mermaid}") || return
  # j and k already scroll in less.
  LESSCHARSET=utf-8 less -S --lesskey-content=$'h left-scroll\nl right-scroll' <<< "$drawing"
}
