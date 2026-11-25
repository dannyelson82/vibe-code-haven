#!/bin/bash
# Runs as root at container start (PID 1 is tini). Sets up the 'claude' user and its home, starts sshd,
# waits for the network, then hands over to supervisord (Claude, ttyd, status, Ollama).
set -u
PUID="${PUID:-99}"; PGID="${PGID:-100}"; H=/home/claude

if [ -n "${TZ:-}" ] && [ -e "/usr/share/zoneinfo/$TZ" ]; then
  ln -sf "/usr/share/zoneinfo/$TZ" /etc/localtime && echo "$TZ" > /etc/timezone
fi

getent group "$PGID" >/dev/null || groupadd -g "$PGID" claudegrp
id claude >/dev/null 2>&1 || useradd -M -u "$PUID" -g "$PGID" -d "$H" -s /bin/bash claude
echo 'claude ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/claude && chmod 440 /etc/sudoers.d/claude

# Android emulator (optional): /dev/kvm passed in from the template
if [ -e /dev/kvm ]; then chgrp "$PGID" /dev/kvm && chmod g+rw /dev/kvm; fi

mkdir -p "$H/.ssh" "$H/.ssh-host" "$H/.claude" "$H/.local/bin"
if [ ! -f "$H/.bashrc" ]; then
  cp /etc/skel/.bashrc /etc/skel/.profile "$H/"
  cat /etc/vibe/bashrc-extra >> "$H/.bashrc"
fi
[ -f "$H/.claude/settings.json" ] || cp /etc/vibe/claude-settings.json "$H/.claude/settings.json"
[ -f "$H/.claude/CLAUDE.md" ] || cp /etc/vibe/CLAUDE.md "$H/.claude/CLAUDE.md"

# SSH host key lives in the home share so the fingerprint never changes across rebuilds
[ -f "$H/.ssh-host/ssh_host_ed25519_key" ] || ssh-keygen -q -t ed25519 -N '' -C vibe-code-haven -f "$H/.ssh-host/ssh_host_ed25519_key"

chown -R "$PUID:$PGID" "$H"
chown -R root:root "$H/.ssh-host" && chmod 700 "$H/.ssh-host" && chmod 600 "$H/.ssh-host/ssh_host_ed25519_key"
chmod 700 "$H/.ssh"
[ -f "$H/.ssh/authorized_keys" ] && chmod 600 "$H/.ssh/authorized_keys"

mkdir -p /run/sshd && /usr/sbin/sshd -e || echo "vibe: sshd did not start" >&2

# Wait for the network (Unraid's Tailscale hook may still be starting): up to about 5 minutes
for _ in $(seq 1 30); do
  curl -s -o /dev/null -m 10 https://github.com && break
  echo "vibe: waiting for network"; sleep 10
done

for d in /dev-share /dev-share/status /dev-share/handoffs /dev-share/results; do
  [ -d /dev-share ] && mkdir -p "$d" && chown "$PUID:$PGID" "$d"
done
[ -d /ai-models ] && mkdir -p /ai-models/ollama && chown "$PUID:$PGID" /ai-models/ollama

exec /usr/bin/supervisord -n -c /etc/supervisor/supervisord.conf
