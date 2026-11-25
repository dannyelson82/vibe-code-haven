# vibe-code-haven

A container image for running Claude Code as an always-on Linux x86 worker on an Unraid server, with an
Nvidia GPU, reached only over Tailscale.

## What's inside

- Ubuntu 24.04, build tools, Python (uv), Node.js 22, Java 17, Docker CLI + buildx (no engine: builds go
  to a separate rootless BuildKit container), GitHub CLI, Ollama.
- `vibe-start.sh` (as root at start): makes the `claude` user (PUID/PGID, passwordless sudo), keeps the SSH
  host key and Claude's sign-in in `/home/claude`, starts sshd (keys only), waits for the network, then
  starts supervisord.
- supervisord runs, as `claude`:
  - `vibe-keeper.sh`: installs Claude Code once, keeps the tmux session `claude` alive;
  - `vibe-claude-loop.sh` (inside tmux): `claude --remote-control "<VIBE_SESSION_NAME>"`, restarted if it
    exits, continuing the last conversation;
  - `vibe-ttyd.sh`: the web terminal on :7681, only with `TTYD_PASSWORD` set;
  - `vibe-status.sh`: `dev-share/status/vibe-code-haven.json` every minute (CPU, memory, disk, GPU, lock);
  - `vibe-ollama.sh`: Ollama on :11434, models on the ai-models share (`VIBE_OLLAMA=0` turns it off).
- `vibe-gpu <command>`: runs a GPU job holding the shared lock `dev-share/gpu_lock`.
- The Console as root goes straight into the live Claude session (`VIBE_NO_ATTACH=1` for a root shell).

## Container settings

| Setting | Value |
|---|---|
| Mounts | `/vibe-code`, `/dev-share`, `/ai-models`, `/home/claude` (its own appdata) |
| Variables | `PUID`, `PGID`, `TZ`, `TTYD_PASSWORD`, `VIBE_SESSION_NAME`, optional `VIBE_UPDATE_DAY` (1–7), `VIBE_OLLAMA` |
| GPU | `--runtime=nvidia`, `NVIDIA_VISIBLE_DEVICES`, `NVIDIA_DRIVER_CAPABILITIES=all` |
| Network | Tailscale only; no port mappings |
| Never | the Docker socket, `--privileged`, other host paths |

## Checks

`scripts/check.sh`: shell syntax (and shellcheck/hadolint when installed), JSON, supervisor config.
