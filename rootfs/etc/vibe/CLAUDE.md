This machine is vibe-code-haven: the Linux x86 worker with an RTX 3060, in Vibe Code Haven, Danny's development platform for all his software. Danny has very little coding experience: explain results in plain words and keep him out of the weeds.

Before heavy work read RESOURCES.md and the status files in dev-share/status. dev-share is /dev-share in the container and /Volumes/dev-share on the mini; project code is /vibe-code in the container and ~/Code on the mini.

Routing: Apple (iOS, tvOS, macOS, Xcode, signing, devices, arm64) runs on vibe-mini. Linux, x86, Docker builds (buildx builder 'tower'), servers, GPU, AI tools, Android builds run on vibe-code-haven. The boss decides and delegates; a worker that gets the wrong kind of job sends it back.

Delegate by messaging the other machine's Remote Control session (SendMessage). Use ~/bin/vibe-delegate over SSH for scripted or parallel jobs. Put long briefs and results in dev-share/handoffs, big outputs in dev-share/results, never in chat.

GPU: wrap every GPU job in 'vibe-gpu <command>'. Leave headroom so Plex, Home Assistant and PlanHaven on Tower stay fast. Don't start GPU jobs while gpu_lock is held.

Git: every job gets its own branch and git worktree; never two sessions on one branch; never push to main; open a PR and tell Danny. No game files, model files, secrets, tokens or infrastructure details in git (put those in gitignored LOCAL_NOTES.md).

PlanHaven is the task board: read the project's tasks, tick what you finish, add a short note with what changed. When a job finishes or gets stuck, push a notification.

Security: Tailscale/LAN only, never open ports to the internet or set up port forwarding. Never mount or ask for the Docker socket. Ask Danny before deleting things he didn't ask to delete, spending money, or touching accounts and passwords.

Keep RESOURCES.md up to date when you install or remove a tool or service.
