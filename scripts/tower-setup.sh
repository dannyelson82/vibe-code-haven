#!/bin/bash
# One-time Tower prep for vibe-code-haven (PlanHaven "Setup guide 1" steps 5-6, plus the templates).
# Run in Unraid's Terminal (>_ top right) as root. Safe to run again. It changes nothing else on the server:
#   - creates the private Docker network vibe-net
#   - creates appdata/vibe-code-haven/home and appdata/buildkitd
#   - makes the folders inside dev-share and ai-models (if those shares exist)
#   - installs the two container templates (buildkitd, vibe-code-haven) into Unraid's user templates
set -eu
RAW="https://raw.githubusercontent.com/dannyelson82/vibe-code-haven/main"
TPL=/boot/config/plugins/dockerMan/templates-user

[ "$(id -u)" = 0 ] || { echo "run this as root in Unraid's Terminal"; exit 1; }

if docker network inspect vibe-net >/dev/null 2>&1; then
  echo "ok: Docker network vibe-net already exists"
else
  docker network create vibe-net >/dev/null && echo "made: Docker network vibe-net"
fi

mkdir -p /mnt/user/appdata/vibe-code-haven/home /mnt/user/appdata/buildkitd
chown -R 99:100 /mnt/user/appdata/vibe-code-haven
echo "ok: appdata folders"

for share in vibe-code dev-share ai-models; do
  if [ -d "/mnt/user/$share" ]; then echo "ok: share $share"; else echo "MISSING: share $share (Shares > Add Share)"; fi
done
if [ -d /mnt/user/dev-share ]; then
  mkdir -p /mnt/user/dev-share/{status,handoffs,jobs,results,keys,locks}
  chown -R 99:100 /mnt/user/dev-share
  echo "ok: dev-share folders"
fi
[ -d /mnt/user/ai-models ] && mkdir -p /mnt/user/ai-models/ollama && chown -R 99:100 /mnt/user/ai-models

mkdir -p "$TPL"
for t in my-buildkitd.xml my-vibe-code-haven.xml; do
  curl -fsSL "$RAW/unraid/$t" -o "$TPL/$t" && echo "ok: template $t"
done

if command -v nvidia-smi >/dev/null && nvidia-smi -L >/dev/null 2>&1; then
  echo "ok: GPU: $(nvidia-smi -L | head -1)"
else
  echo "CHECK: nvidia-smi doesn't list a GPU (Plugins > Nvidia Driver)"
fi
grep -q 'DOCKER_USER_NETWORKS="preserve"' /boot/config/docker.cfg 2>/dev/null \
  && echo "ok: Docker keeps user-defined networks" \
  || echo "CHECK: Settings > Docker > Advanced: 'Preserve user defined networks' = Yes (stop Docker to change it), or vibe-net goes away after a reboot"

echo
echo "Next: Docker > Add Container > Template: buildkitd > Apply; then vibe-code-haven (set TTYD_PASSWORD and TZ) > Apply."
