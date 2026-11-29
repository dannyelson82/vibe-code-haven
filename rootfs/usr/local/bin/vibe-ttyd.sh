#!/bin/bash
# Runs as claude under supervisor: the web terminal on :7681, always with a password (TTYD_PASSWORD).
# It opens the live 'claude' tmux session; Ctrl-b d leaves without stopping Claude.
if [ -z "${TTYD_PASSWORD:-}" ]; then
  echo "vibe-ttyd: TTYD_PASSWORD isn't set, so the web terminal stays off (it never runs without a password)" >&2
  exec sleep infinity
fi
# ttyd prints 'credential: <base64 of user:password>' at startup, and supervisor sends
# this program's output to the Docker log. Drop that line; keep everything else.
exec > >(grep --line-buffered -v -i 'credential' >&1) 2>&1
exec ttyd -W -p 7681 -t titleFixed="Vibe Code Haven" -c "claude:$TTYD_PASSWORD" \
  bash -lc 'tmux attach -t claude 2>/dev/null || { echo "Claude is starting; opening a shell."; exec bash -l; }'
