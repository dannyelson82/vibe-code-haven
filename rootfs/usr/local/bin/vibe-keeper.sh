#!/bin/bash
# Runs as claude under supervisor. Installs Claude Code once (into /home/claude, so it survives rebuilds
# and updates itself), then keeps the tmux session 'claude' alive with vibe-claude-loop.sh inside it.
export HOME=/home/claude USER=claude
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin"
WORK=/vibe-code; [ -d "$WORK" ] || WORK="$HOME"

if ! command -v claude >/dev/null 2>&1; then
  echo "vibe-keeper: installing Claude Code"
  curl -fsSL https://claude.ai/install.sh | bash || echo "vibe-keeper: install failed, will retry" >&2
fi

while true; do
  if ! tmux has-session -t claude 2>/dev/null; then
    echo "vibe-keeper: starting tmux session 'claude' in $WORK"
    tmux new-session -d -s claude -c "$WORK" /usr/local/bin/vibe-claude-loop.sh
  fi
  sleep 15
done
