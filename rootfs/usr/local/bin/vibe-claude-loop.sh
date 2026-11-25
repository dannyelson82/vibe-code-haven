#!/bin/bash
# Runs inside the tmux session 'claude'. Keeps an interactive Claude Code session with Remote Control
# running, so the Console, ttyd and the Claude app all show the same conversation. If Claude exits or
# crashes it starts again after 10 seconds, picking up the last conversation when there is one.
export HOME=/home/claude USER=claude
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/bin:/bin"
NAME="${VIBE_SESSION_NAME:-Vibe Code Haven (Tower)}"
LOG="$HOME/.claude/vibe-loop.log"

while true; do
  if ! command -v claude >/dev/null 2>&1; then
    echo "Claude Code isn't installed yet; vibe-keeper is installing it. Trying again in 30 seconds."
    sleep 30; continue
  fi
  # Optional update day (VIBE_UPDATE_DAY=1 is Monday): update before starting
  if [ -n "${VIBE_UPDATE_DAY:-}" ] && [ "$(date +%u)" = "$VIBE_UPDATE_DAY" ]; then
    stamp="$HOME/.claude/vibe-updated-$(date +%F)"
    [ -f "$stamp" ] || { claude update && touch "$stamp"; }
  fi
  echo "$(date -Is) starting Claude ($NAME)" >> "$LOG"
  claude --continue --remote-control "$NAME" || claude --remote-control "$NAME"
  echo "$(date -Is) Claude exited ($?), restarting in 10 s" >> "$LOG"
  sleep 10
done
